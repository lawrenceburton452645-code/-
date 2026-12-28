param(
  [string]$DraftName = ""
)

$ErrorActionPreference = "Stop"
$DraftRoot = if ($env:CAPCUT_DRAFT_ROOT -and (Test-Path $env:CAPCUT_DRAFT_ROOT)) { $env:CAPCUT_DRAFT_ROOT } elseif (Test-Path "D:\CapCut Drafts") { "D:\CapCut Drafts" } else { Join-Path $env:LOCALAPPDATA "CapCut\User Data\Projects\com.lveditor.draft" }

if (-not (Test-Path $DraftRoot)) {
  throw "CapCut draft root not found: $DraftRoot"
}

if ([string]::IsNullOrWhiteSpace($DraftName)) {
  Write-Output "CapCut Drafts Root: $DraftRoot"
  Get-ChildItem $DraftRoot -Directory | Sort-Object LastWriteTime -Descending | ForEach-Object {
    $dc = Join-Path $_.FullName "draft_content.json"
    $durStr = "?"
    if (Test-Path $dc) {
      try {
        $j = Get-Content -Raw -Encoding UTF8 $dc | ConvertFrom-Json
        $durStr = "{0:F2}s" -f ($j.duration / 1000000.0)
      } catch {}
    }
    Write-Output ("- {0} | dur={1} | modified={2}" -f $_.Name, $durStr, $_.LastWriteTime.ToString("yyyy-MM-dd HH:mm:ss"))
  }
  exit 0
}

$draftDir = Join-Path $DraftRoot $DraftName
if (-not (Test-Path $draftDir)) {
  throw "Draft not found: $draftDir"
}

$projFile = Join-Path $draftDir "Timelines\project.json"
if (Test-Path $projFile) {
  $proj = Get-Content -Raw -Encoding UTF8 $projFile | ConvertFrom-Json
  Write-Output "Draft: $DraftName (Main Timeline: $($proj.main_timeline_id))"
  foreach ($tl in $proj.timelines) {
    if ($tl.is_marked_delete) { continue }
    $tlFile = Join-Path $draftDir ("Timelines\" + $tl.id + "\draft_content.json")
    if (Test-Path $tlFile) {
      $j = Get-Content -Raw -Encoding UTF8 $tlFile | ConvertFrom-Json
      $dur = [math]::Round($j.duration / 1000000.0, 3)
      $trackSummary = ($j.tracks | ForEach-Object { "$($_.type)($($_.segments.Count))" }) -join ", "
      Write-Output ("  * {0} | id={1} | dur={2}s | tracks: {3}" -f $tl.name, $tl.id, $dur, $trackSummary)
    }
  }
} else {
  $dc = Join-Path $draftDir "draft_content.json"
  $j = Get-Content -Raw -Encoding UTF8 $dc | ConvertFrom-Json
  $dur = [math]::Round($j.duration / 1000000.0, 3)
  $trackSummary = ($j.tracks | ForEach-Object { "$($_.type)($($_.segments.Count))" }) -join ", "
  Write-Output "Draft: $DraftName | dur=${dur}s | tracks: $trackSummary"
}
