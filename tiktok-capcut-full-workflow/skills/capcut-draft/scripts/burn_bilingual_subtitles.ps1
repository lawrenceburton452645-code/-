param(
  [Parameter(Mandatory=$true)][string]$VideoPath,
  [Parameter(Mandatory=$true)][string]$BilingualSrtPath,
  [Parameter(Mandatory=$true)][string]$OutputPath
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

function Find-FFmpeg {
  $found = @()
  foreach ($root in @("D:\CapCut", (Join-Path $env:LOCALAPPDATA "CapCut\Apps"), (Join-Path $env:LOCALAPPDATA "JianyingPro\Apps"))) {
    if (Test-Path $root) {
      $found += Get-ChildItem $root -Filter "ffmpeg.exe" -Recurse -Depth 2 -ErrorAction SilentlyContinue
    }
  }
  $best = $found | Sort-Object LastWriteTime -Descending | Select-Object -First 1
  if ($best) { return $best.FullName }
  $cmd = Get-Command ffmpeg -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }
  throw "ffmpeg.exe not found."
}

function Get-VideoDims([string]$ff, [string]$vp) {
  $prevEAP = $ErrorActionPreference; $ErrorActionPreference = "Continue"
  $info = (& $ff -hide_banner -i $vp 2>&1 | ForEach-Object { $_.ToString() }) -join "`n"
  $ErrorActionPreference = $prevEAP
  if ($info -match 'Video:.*?,\s*(\d{3,4})x(\d{3,4})') {
    return @{ w = [int]$Matches[1]; h = [int]$Matches[2] }
  }
  return @{ w = 480; h = 854 }
}

function Parse-SrtSec([string]$t) {
  if ($t -match '(\d+):(\d+):(\d+)[,\.](\d+)') {
    $h = [int]$Matches[1]; $m = [int]$Matches[2]; $s = [int]$Matches[3]
    $ms = [int]($Matches[4].PadRight(3, '0').Substring(0, 3))
    return ($h * 3600 + $m * 60 + $s + $ms / 1000.0)
  }
  return 0.0
}

function Parse-BilingualSrt([string]$path) {
  $raw = [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)
  $blocks = [regex]::Split($raw.Trim(), "(\r?\n){2,}")
  $items = New-Object System.Collections.Generic.List[object]
  foreach ($b in $blocks) {
    $lines = @($b -split "\r?\n" | Where-Object { $_.Trim() -ne "" })
    if ($lines.Count -lt 3) { continue }
    $ti = -1
    for ($i = 0; $i -lt $lines.Count; $i++) { if ($lines[$i] -match '-->') { $ti = $i; break } }
    if ($ti -lt 0 -or ($ti + 1) -ge $lines.Count) { continue }
    $parts = $lines[$ti] -split '\s*-->\s*'
    $st = Parse-SrtSec $parts[0].Trim()
    $et = Parse-SrtSec $parts[1].Trim()
    $en = $lines[$ti + 1].Trim()
    $zh = if (($ti + 2) -lt $lines.Count) { ($lines[($ti + 2)..($lines.Count - 1)] -join " ").Trim() } else { "" }
    if ($et -gt $st -and ($en -ne "" -or $zh -ne "")) {
      $items.Add([PSCustomObject]@{ start = $st; end = $et; en = $en; zh = $zh })
    }
  }
  return $items
}

function Render-SubPng([string]$enText, [string]$zhText, [int]$vidW, [int]$vidH, [string]$outPng) {
  $scale = $vidW / 480.0
  $padX = [int][Math]::Round(18 * $scale)
  $padY = [int][Math]::Round(10 * $scale)
  $maxW = $vidW - ($padX * 2)
  $boxH = [int][Math]::Round(230 * $scale)

  $bmp = New-Object System.Drawing.Bitmap($vidW, $boxH, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
  $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
  $g.Clear([System.Drawing.Color]::Transparent)

  $enFont = New-Object System.Drawing.Font("Arial", [float](16.5 * $scale), [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
  $zhFont = New-Object System.Drawing.Font("Microsoft YaHei", [float](17.5 * $scale), [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)

  $sf = New-Object System.Drawing.StringFormat
  $sf.Alignment = [System.Drawing.StringAlignment]::Center
  $sf.LineAlignment = [System.Drawing.StringAlignment]::Near

  $enSize = if ($enText) { $g.MeasureString($enText, $enFont, $maxW, $sf) } else { New-Object System.Drawing.SizeF(0, 0) }
  $zhSize = if ($zhText) { $g.MeasureString($zhText, $zhFont, $maxW, $sf) } else { New-Object System.Drawing.SizeF(0, 0) }

  $gap = [int][Math]::Round(5 * $scale)
  $contentW = [Math]::Min($maxW, [int][Math]::Ceiling([Math]::Max($enSize.Width, $zhSize.Width))) + [int][Math]::Round(24 * $scale)
  $contentH = [int][Math]::Ceiling($enSize.Height + $zhSize.Height + $gap) + ($padY * 2)
  $bgX = [int](($vidW - $contentW) / 2)
  $bgY = [Math]::Max(2, ($boxH - $contentH - [int][Math]::Round(6 * $scale)))

  # Rounded semi-transparent dark backdrop for high contrast on any footage
  $r = [int][Math]::Round(12 * $scale)
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath
  $path.AddArc($bgX, $bgY, $r, $r, 180, 90)
  $path.AddArc($bgX + $contentW - $r, $bgY, $r, $r, 270, 90)
  $path.AddArc($bgX + $contentW - $r, $bgY + $contentH - $r, $r, $r, 0, 90)
  $path.AddArc($bgX, $bgY + $contentH - $r, $r, $r, 90, 90)
  $path.CloseFigure()
  $bgBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(165, 10, 12, 16))
  $g.FillPath($bgBrush, $path)

  $shadowBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(230, 0, 0, 0))
  $whiteBrush  = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 255, 255, 255))
  $yellowBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 255, 226, 74))

  $yCur = $bgY + $padY
  if ($enText) {
    $enH = [float]($enSize.Height + 6)
    $rectEn = New-Object System.Drawing.RectangleF([float]$padX, [float]$yCur, [float]$maxW, $enH)
    foreach ($ox in -1,0,1) { foreach ($oy in -1,0,1) {
      if ($ox -ne 0 -or $oy -ne 0) {
        $g.DrawString($enText, $enFont, $shadowBrush, (New-Object System.Drawing.RectangleF([float]($padX + $ox), [float]($yCur + $oy), [float]$maxW, $enH)), $sf)
      }
    }}
    $g.DrawString($enText, $enFont, $whiteBrush, $rectEn, $sf)
    $yCur += [int][Math]::Ceiling($enSize.Height) + $gap
  }
  if ($zhText) {
    $zhH = [float]($zhSize.Height + 6)
    $rectZh = New-Object System.Drawing.RectangleF([float]$padX, [float]$yCur, [float]$maxW, $zhH)
    foreach ($ox in -1,0,1) { foreach ($oy in -1,0,1) {
      if ($ox -ne 0 -or $oy -ne 0) {
        $g.DrawString($zhText, $zhFont, $shadowBrush, (New-Object System.Drawing.RectangleF([float]($padX + $ox), [float]($yCur + $oy), [float]$maxW, $zhH)), $sf)
      }
    }}
    $g.DrawString($zhText, $zhFont, $yellowBrush, $rectZh, $sf)
  }

  $bmp.Save($outPng, [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose(); $enFont.Dispose(); $zhFont.Dispose(); $sf.Dispose()
  $path.Dispose(); $bgBrush.Dispose(); $shadowBrush.Dispose(); $whiteBrush.Dispose(); $yellowBrush.Dispose()
}

$ff = Find-FFmpeg
$dims = Get-VideoDims $ff $VideoPath
$subs = Parse-BilingualSrt $BilingualSrtPath
if ($subs.Count -eq 0) { throw "No subtitle entries found in $BilingualSrtPath" }

$tmpDir = Join-Path $env:TEMP ("agy_bilingual_" + [guid]::NewGuid().ToString("N").Substring(0,8))
New-Item -ItemType Directory -Force -Path $tmpDir | Out-Null

try {
  $ffArgs = New-Object System.Collections.Generic.List[string]
  $ffArgs.Add("-y"); $ffArgs.Add("-hide_banner"); $ffArgs.Add("-loglevel"); $ffArgs.Add("error")
  $ffArgs.Add("-i"); $ffArgs.Add($VideoPath)

  $fcParts = New-Object System.Collections.Generic.List[string]
  $prevLabel = "[0:v]"
  $marginBottom = [int][Math]::Round($dims.h * 0.11)

  for ($i = 0; $i -lt $subs.Count; $i++) {
    $s = $subs[$i]
    $png = Join-Path $tmpDir ("sub_{0:D3}.png" -f $i)
    Render-SubPng $s.en $s.zh $dims.w $dims.h $png
    $ffArgs.Add("-i"); $ffArgs.Add($png)

    $inIdx = $i + 1
    $outLabel = if ($i -eq ($subs.Count - 1)) { "[vout]" } else { "[v$inIdx]" }
    $stStr = ("{0:F3}" -f $s.start)
    $etStr = ("{0:F3}" -f $s.end)
    $fcParts.Add("${prevLabel}[${inIdx}:v]overlay=0:(H-h-${marginBottom}):enable='between(t,${stStr},${etStr})'${outLabel}")
    $prevLabel = $outLabel
  }

  $fcFile = Join-Path $tmpDir "filter.txt"
  $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
  [System.IO.File]::WriteAllText($fcFile, ($fcParts -join ";`n"), $utf8NoBom)

  $ffArgs.Add("-filter_complex_script"); $ffArgs.Add($fcFile)
  $ffArgs.Add("-map"); $ffArgs.Add("[vout]")
  $ffArgs.Add("-map"); $ffArgs.Add("0:a:0?")
  $ffArgs.Add("-c:v"); $ffArgs.Add("h264_mf")
  $ffArgs.Add("-b:v"); $ffArgs.Add("2500k")
  $ffArgs.Add("-pix_fmt"); $ffArgs.Add("yuv420p")
  $ffArgs.Add("-c:a"); $ffArgs.Add("copy")
  $ffArgs.Add("-movflags"); $ffArgs.Add("+faststart")
  $ffArgs.Add($OutputPath)

  & $ff @($ffArgs.ToArray())
  if ($LASTEXITCODE -ne 0) { throw "ffmpeg burn failed with exit code $LASTEXITCODE" }
  Write-Output "BURNED OK ($($subs.Count) bilingual captions): $OutputPath"
} finally {
  Remove-Item -Recurse -Force $tmpDir -ErrorAction SilentlyContinue
}
