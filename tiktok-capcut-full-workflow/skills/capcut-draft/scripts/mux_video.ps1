param(
  [Parameter(Mandatory=$true)][string]$VideoPath,
  [Parameter(Mandatory=$true)][string]$AudioPath,
  [Parameter(Mandatory=$true)][string]$OutputPath,
  [switch]$NoLoudNorm
)

$ErrorActionPreference = "Stop"

function Find-FFmpeg {
  $apps = @()
  foreach ($root in @("D:\CapCut", (Join-Path $env:LOCALAPPDATA "CapCut\Apps"), (Join-Path $env:LOCALAPPDATA "JianyingPro\Apps"))) {
    if (Test-Path $root) {
      $apps += Get-ChildItem $root -Filter "ffmpeg.exe" -Recurse -Depth 2 -ErrorAction SilentlyContinue
    }
  }
  $best = $apps | Sort-Object LastWriteTime -Descending | Select-Object -First 1
  if ($best) { return $best.FullName }
  $cmd = Get-Command ffmpeg -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }
  throw "ffmpeg.exe not found in CapCut, JianyingPro, or PATH."
}

$ff = Find-FFmpeg
$filter = if ($NoLoudNorm) {
  "[1:a]aformat=sample_rates=44100:channel_layouts=stereo,apad[aout]"
} else {
  "[1:a]aformat=sample_rates=44100:channel_layouts=stereo,loudnorm=I=-16:TP=-1.5:LRA=11,apad[aout]"
}

& $ff -y -hide_banner -loglevel error -i $VideoPath -i $AudioPath `
  -filter_complex $filter `
  -map 0:v:0 -map "[aout]" -c:v copy -c:a aac -b:a 192k -shortest -movflags +faststart $OutputPath

if ($LASTEXITCODE -ne 0) { throw "ffmpeg mux failed with exit code $LASTEXITCODE" }
Write-Output "Muxed successfully: $OutputPath"
