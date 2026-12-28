param(
  [Parameter(Mandatory=$true)][string]$InputPath,
  [string]$OutputPath = "",
  [int]$MaxHeight = 480,
  [string]$VideoBitrate = "750k",
  [double]$StartSec = -1,
  [double]$DurationSec = -1,
  [int]$TimecodeFps = 0,
  [switch]$NoTimecode
)

$ErrorActionPreference = "Stop"
if (-not (Test-Path $InputPath)) { throw "Input video not found: $InputPath" }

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

if (-not $OutputPath) {
  $dir = Split-Path -Parent $InputPath
  $base = [System.IO.Path]::GetFileNameWithoutExtension($InputPath)
  $OutputPath = Join-Path $dir ($base + "_proxy.mp4")
}
$outDir = Split-Path -Parent $OutputPath
if ($outDir -and -not (Test-Path $outDir)) { New-Item -ItemType Directory -Force -Path $outDir | Out-Null }

# Probe duration using ffmpeg stderr (PowerShell 5.1 safe)
$oldEap = $ErrorActionPreference
$ErrorActionPreference = "Continue"
$probeLines = (& $ff -hide_banner -i $InputPath 2>&1 | ForEach-Object { "$_" }) -join "`n"
$ErrorActionPreference = $oldEap
$totalDur = 0.0
if ($probeLines -match 'Duration:\s*(\d+):(\d+):(\d+(?:\.\d+)?)') {
  $totalDur = [int]$Matches[1] * 3600 + [int]$Matches[2] * 60 + [double]$Matches[3]
}
$hasAudio = ($probeLines -match 'Stream #\d+:\d+.*Audio:')

$effStart = if ($StartSec -gt 0) { $StartSec } else { 0.0 }
$effDur = if ($DurationSec -gt 0) { $DurationSec } else { [Math]::Max(1.0, $totalDur - $effStart) }

$tmpDir = Join-Path "D:\Codex\tmp_proxy" ("tc_" + [guid]::NewGuid().ToString("N").Substring(0,8))
try {
  $ffArgs = New-Object System.Collections.Generic.List[string]
  $ffArgs.Add("-y"); $ffArgs.Add("-hide_banner"); $ffArgs.Add("-loglevel"); $ffArgs.Add("error")
  if ($StartSec -gt 0) {
    $ffArgs.Add("-ss"); $ffArgs.Add(("{0:F3}" -f $StartSec))
  }
  if ($DurationSec -gt 0) {
    $ffArgs.Add("-t"); $ffArgs.Add(("{0:F3}" -f $DurationSec))
  }
  $ffArgs.Add("-i"); $ffArgs.Add($InputPath)

  if (-not $NoTimecode) {
    New-Item -ItemType Directory -Force -Path $tmpDir | Out-Null
    Add-Type -AssemblyName System.Drawing
    $tcFps = if ($TimecodeFps -gt 0) { $TimecodeFps } elseif ($effDur -le 60.0) { 10 } else { 5 }
    $frameCount = [int][Math]::Ceiling($effDur * $tcFps) + 2
    $w = 132; $h = 34
    $font = New-Object System.Drawing.Font("Consolas", 15, [System.Drawing.FontStyle]::Bold)
    $bgBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(190, 0, 0, 0))
    $fgBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 255, 230, 0))
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    $rect = New-Object System.Drawing.RectangleF(0, 0, $w, $h)

    for ($i = 0; $i -lt $frameCount; $i++) {
      $sec = $effStart + ($i / [double]$tcFps)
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
      $bmp.Save((Join-Path $tmpDir ("tc_{0:D5}.png" -f $i)), [System.Drawing.Imaging.ImageFormat]::Png)
      $bmp.Dispose()
    }
    $font.Dispose(); $bgBrush.Dispose(); $fgBrush.Dispose(); $sf.Dispose()

    $ffArgs.Add("-framerate"); $ffArgs.Add("$tcFps")
    $ffArgs.Add("-i"); $ffArgs.Add((Join-Path $tmpDir "tc_%05d.png"))
    $ffArgs.Add("-filter_complex"); $ffArgs.Add("[0:v]scale=-2:${MaxHeight},fps=24[base];[base][1:v]overlay=8:8:shortest=1[vout]")
    $ffArgs.Add("-map"); $ffArgs.Add("[vout]")
    if ($hasAudio) {
      $ffArgs.Add("-map"); $ffArgs.Add("0:a:0?")
    }
  } else {
    $ffArgs.Add("-vf"); $ffArgs.Add("scale=-2:${MaxHeight},fps=24")
  }

  $ffArgs.Add("-c:v"); $ffArgs.Add("h264_mf")
  $ffArgs.Add("-b:v"); $ffArgs.Add($VideoBitrate)
  $ffArgs.Add("-pix_fmt"); $ffArgs.Add("yuv420p")
  if ($hasAudio) {
    $ffArgs.Add("-c:a"); $ffArgs.Add("aac")
    $ffArgs.Add("-b:a"); $ffArgs.Add("64k")
    $ffArgs.Add("-ac"); $ffArgs.Add("1")
  } else {
    $ffArgs.Add("-an")
  }
  $ffArgs.Add("-movflags"); $ffArgs.Add("+faststart")
  $ffArgs.Add($OutputPath)

  & $ff @ffArgs
  if ($LASTEXITCODE -ne 0) { throw "ffmpeg proxy transcode failed (exit $LASTEXITCODE)" }
  $sizeMB = [Math]::Round((Get-Item $OutputPath).Length / 1MB, 2)
  Write-Output "PROXY OK (${sizeMB} MB, dur=$([Math]::Round($effDur,1))s, audio=$hasAudio, timecode=$(-not $NoTimecode)): $OutputPath"
} finally {
  if (Test-Path $tmpDir) { Remove-Item -Recurse -Force $tmpDir -ErrorAction SilentlyContinue }
}
