param(
  [Parameter(Mandatory=$true)][string]$DraftName,
  [Parameter(Mandatory=$true)][string]$TimelineName,
  [Parameter(Mandatory=$true)][string]$OutputPath,
  [int]$MaxHeight = 480,
  [string]$VideoBitrate = "750k",
  [int]$TimecodeFps = 0,
  [switch]$NoTimecode
)

$ErrorActionPreference = "Stop"
$candidateRoots = @()
if ($env:CAPCUT_DRAFT_ROOT) { $candidateRoots += $env:CAPCUT_DRAFT_ROOT }
$candidateRoots += "D:\CapCut Drafts"
$candidateRoots += (Join-Path $env:LOCALAPPDATA "CapCut\User Data\Projects\com.lveditor.draft")
$srcDir = $null
foreach ($root in $candidateRoots) {
  if ($root) {
    $cand = Join-Path $root $DraftName
    if (Test-Path $cand) { $srcDir = $cand; break }
  }
}
if (-not $srcDir) { throw "Draft '$DraftName' not found in any root: $($candidateRoots -join '; ')" }

function Find-FFmpeg {
  $candidates = @("D:\CapCut", (Join-Path $env:LOCALAPPDATA "CapCut\Apps"), (Join-Path $env:LOCALAPPDATA "JianyingPro\Apps"))
  $found = @()
  foreach ($root in $candidates) {
    if (Test-Path $root) {
      $found += Get-ChildItem $root -Filter "ffmpeg.exe" -Recurse -Depth 2 -ErrorAction SilentlyContinue
    }
  }
  $best = $found | Sort-Object LastWriteTime -Descending | Select-Object -First 1
  if ($best) { return $best.FullName }
  $cmd = Get-Command ffmpeg -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }
  throw "ffmpeg.exe not found under D:\CapCut, CapCut\Apps, or PATH"
}

$ff = Find-FFmpeg
$projFile = Join-Path $srcDir "Timelines\project.json"
$dcPath = Join-Path $srcDir "draft_content.json"
if (Test-Path $projFile) {
  $proj = Get-Content -Raw -Encoding UTF8 $projFile | ConvertFrom-Json
  $tl = $proj.timelines | Where-Object { (-not $_.is_marked_delete) -and ($_.name -eq $TimelineName -or $_.id -eq $TimelineName) } | Select-Object -First 1
  if (-not $tl) { throw "Timeline '$TimelineName' not found in $DraftName" }
  $dcPath = Join-Path $srcDir ("Timelines\" + $tl.id + "\draft_content.json")
}

$dc = Get-Content -Raw -Encoding UTF8 $dcPath | ConvertFrom-Json
$vidTrack = $dc.tracks | Where-Object { $_.type -eq 'video' } | Select-Object -First 1
if (-not $vidTrack -or $vidTrack.segments.Count -eq 0) { throw "No video segments in $TimelineName" }

$vidMap = @{}
foreach ($v in $dc.materials.videos) { $vidMap[$v.id] = $v }

$tmpDir = Join-Path "D:\Codex\tmp_proxy" ("tlprev_" + [guid]::NewGuid().ToString("N").Substring(0,8))
New-Item -ItemType Directory -Force -Path $tmpDir | Out-Null

try {
  $listLines = New-Object System.Collections.Generic.List[string]
  $segs = $vidTrack.segments | Sort-Object { $_.target_timerange.start }
  $idx = 0
  $totalTgtDur = 0.0
  foreach ($s in $segs) {
    $mat = $vidMap[$s.material_id]
    if (-not $mat) { continue }
    $srcFile = $mat.path
    if ($s.reverse -and $mat.reverse_path) {
      $rp = $mat.reverse_path -replace '##_draftpath_placeholder_[^#]+_##/', ''
      $cand = Join-Path $srcDir ($rp -replace '/', '\')
      if (Test-Path $cand) { $srcFile = $cand }
    } elseif ($srcFile -match '##_draftpath_placeholder_[^#]+_##/(.+)') {
      $srcFile = Join-Path $srcDir ($Matches[1] -replace '/', '\')
    }
    if (-not (Test-Path $srcFile)) { continue }

    $stSec = [double]$s.source_timerange.start / 1000000.0
    $srcDur = [double]$s.source_timerange.duration / 1000000.0
    $tgtDur = [double]$s.target_timerange.duration / 1000000.0
    $spd = if ($tgtDur -gt 0.01) { $srcDur / $tgtDur } else { 1.0 }

    $oldEap = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $probeText = (& $ff -hide_banner -i $srcFile 2>&1 | ForEach-Object { "$_" }) -join "`n"
    $ErrorActionPreference = $oldEap
    $hasAudio = ($probeText -match 'Stream #\d+:\d+.*Audio:')

    $clipOut = Join-Path $tmpDir ("seg_{0:D3}.mp4" -f $idx)
    $vf = "setpts=PTS/$('{0:F4}' -f $spd),scale=-2:$MaxHeight,fps=24"
    if ($hasAudio) {
      $atempoChain = @()
      $rem = $spd
      while ($rem -gt 2.0) { $atempoChain += "atempo=2.0"; $rem /= 2.0 }
      while ($rem -lt 0.5) { $atempoChain += "atempo=0.5"; $rem /= 0.5 }
      $atempoChain += ("atempo={0:F4}" -f $rem)
      $af = $atempoChain -join ","
      & $ff -y -hide_banner -loglevel error -ss ("{0:F3}" -f $stSec) -t ("{0:F3}" -f $srcDur) -i $srcFile `
        -vf $vf -af $af -c:v h264_mf -b:v $VideoBitrate -pix_fmt yuv420p -c:a aac -b:a 64k -ac 1 -ar 44100 $clipOut
    } else {
      & $ff -y -hide_banner -loglevel error -ss ("{0:F3}" -f $stSec) -t ("{0:F3}" -f $srcDur) -i $srcFile `
        -f lavfi -t ("{0:F3}" -f $tgtDur) -i "anullsrc=channel_layout=mono:sample_rate=44100" `
        -map 0:v:0 -map 1:a:0 -vf $vf -c:v h264_mf -b:v $VideoBitrate -pix_fmt yuv420p -c:a aac -b:a 64k -shortest $clipOut
    }
    if ($LASTEXITCODE -eq 0 -and (Test-Path $clipOut)) {
      $listLines.Add("file '" + ($clipOut -replace "'", "'\''") + "'")
      $totalTgtDur += $tgtDur
      $idx++
    }
  }
  if ($listLines.Count -eq 0) { throw "Failed to render any segments from $TimelineName" }
  $listFile = Join-Path $tmpDir "concat.txt"
  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($listFile, ($listLines -join "`r`n"), $utf8NoBom)

  $concatOut = if ($NoTimecode) { $OutputPath } else { Join-Path $tmpDir "concat_raw.mp4" }
  $outDir = Split-Path -Parent $OutputPath
  if ($outDir -and -not (Test-Path $outDir)) { New-Item -ItemType Directory -Force -Path $outDir | Out-Null }

  & $ff -y -hide_banner -loglevel error -f concat -safe 0 -i $listFile -c copy -movflags +faststart $concatOut
  if ($LASTEXITCODE -ne 0) { throw "Concat failed for $TimelineName" }

  if (-not $NoTimecode) {
    $tcDir = Join-Path $tmpDir "tc"
    New-Item -ItemType Directory -Force -Path $tcDir | Out-Null
    Add-Type -AssemblyName System.Drawing
    $tcFps = if ($TimecodeFps -gt 0) { $TimecodeFps } elseif ($totalTgtDur -le 60.0) { 10 } else { 5 }
    $frameCount = [int][Math]::Ceiling([Math]::Max(1.0, $totalTgtDur) * $tcFps) + 2
    $w = 132; $h = 34
    $font = New-Object System.Drawing.Font("Consolas", 15, [System.Drawing.FontStyle]::Bold)
    $bgBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(190, 0, 0, 0))
    $fgBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 255, 230, 0))
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    $rect = New-Object System.Drawing.RectangleF(0, 0, $w, $h)
    for ($i = 0; $i -lt $frameCount; $i++) {
      $sec = $i / [double]$tcFps
      $mm = [int][Math]::Floor($sec / 60.0)
      $ss = $sec - ($mm * 60.0)
      $label = "{0:D2}:{1:00.0}" -f $mm, $ss
      $bmp = New-Object System.Drawing.Bitmap($w, $h, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
      $g = [System.Drawing.Graphics]::FromImage($bmp)
      $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
      $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
      $g.Clear([System.Drawing.Color]::Transparent)
      $g.FillRectangle($bgBrush, 0, 0, $w, $h)
      $g.DrawString($label, $font, $fgBrush, $rect, $sf)
      $g.Dispose()
      $bmp.Save((Join-Path $tcDir ("tc_{0:D5}.png" -f $i)), [System.Drawing.Imaging.ImageFormat]::Png)
      $bmp.Dispose()
    }
    $font.Dispose(); $bgBrush.Dispose(); $fgBrush.Dispose(); $sf.Dispose()

    & $ff -y -hide_banner -loglevel error -i $concatOut -framerate $tcFps -i (Join-Path $tcDir "tc_%05d.png") `
      -filter_complex "[0:v][1:v]overlay=8:8:shortest=1[vout]" -map "[vout]" -map "0:a:0?" `
      -c:v h264_mf -b:v $VideoBitrate -pix_fmt yuv420p -c:a copy -movflags +faststart $OutputPath
    if ($LASTEXITCODE -ne 0) { throw "Timecode overlay failed for $TimelineName" }
  }

  $sizeMB = [Math]::Round((Get-Item $OutputPath).Length / 1MB, 2)
  Write-Output "PREVIEW OK ($idx clips, ${sizeMB} MB, audio=True, timecode=$(-not $NoTimecode)): $OutputPath"
} finally {
  Remove-Item -Recurse -Force $tmpDir -ErrorAction SilentlyContinue
}
