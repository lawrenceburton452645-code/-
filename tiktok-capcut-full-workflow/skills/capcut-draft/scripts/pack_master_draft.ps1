<#
.SYNOPSIS
  Universal multi-timeline CapCut Desktop draft packager.
  Packs N timelines from a source CapCut draft into ONE new multi-timeline CapCut draft with:
    - Normalized voiceover audio (Resources/vo_<tag>.m4a, volume 1.0)
    - Dual independent native editable subtitle tracks (upper white EN + lower yellow ZH)
    - Preserved original video clip audio (unless -MuteVideoClips is passed)
    - Preserved stickers, text tracks, and original SFX tracks lowered to -SfxVolume (default 0.28)
    - Zero-space NTFS hard-linked root reverse-playback .mp4 caches
    - Full CapCut schema integrity (dc.id == tlId, project.json + .bak, template-2.tmp, draft.extra, attachment_editing.json)

.PARAMETER SourceDraft
  Name of the source draft folder under com.lveditor.draft (e.g. "1211 (1)").

.PARAMETER MasterDraftName
  Name of the new multi-timeline draft to create (never overwrite an open draft).

.PARAMETER ManifestJsonPath
  Path to a JSON array of timeline items:
  [
    {
      "tag": "tl01",
      "srcTl": "时间线01",
      "newTl": "01_时间线01_脚本1_音色1",
      "audioPath": "C:\\...\\vo_tl01.m4a",
      "enSrtPath": "C:\\...\\tl01_en.srt",
      "zhSrtPath": "C:\\...\\tl01_zh.srt"
    }
  ]

.PARAMETER SfxVolume
  Volume for preserved original SFX audio tracks (default 0.28).

.PARAMETER MuteVideoClips
  Optional switch to mute original video clip audio (off by default to preserve original sound).
#>
param(
  [Parameter(Mandatory=$true)][string]$SourceDraft,
  [Parameter(Mandatory=$true)][string]$MasterDraftName,
  [Parameter(Mandatory=$true)][string]$ManifestJsonPath,
  [double]$SfxVolume = 0.28,
  [switch]$MuteVideoClips
)

$ErrorActionPreference = "Stop"
$draftRoot = if ($env:CAPCUT_DRAFT_ROOT -and (Test-Path $env:CAPCUT_DRAFT_ROOT)) { $env:CAPCUT_DRAFT_ROOT } elseif (Test-Path "D:\CapCut Drafts") { "D:\CapCut Drafts" } else { Join-Path $env:LOCALAPPDATA "CapCut\User Data\Projects\com.lveditor.draft" }
$skillScript = Join-Path $PSScriptRoot "create_draft_from_timeline.ps1"
$srcDir = Join-Path $draftRoot $SourceDraft
$masterDir = Join-Path $draftRoot $MasterDraftName
$masterDirSlash = $masterDir -replace '\\', '/'
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

if (-not (Test-Path $srcDir)) { throw "Source draft not found: $srcDir" }
if (-not (Test-Path $ManifestJsonPath)) { throw "Manifest JSON not found: $ManifestJsonPath" }

$parsed = Get-Content -Raw -Encoding UTF8 $ManifestJsonPath | ConvertFrom-Json
$items = if ($parsed -is [System.Array]) { $parsed } else { @($parsed) }
if ($items.Count -eq 0) { throw "Manifest JSON is empty." }

function Invoke-SingleTimelineBuild([object]$it, [string]$targetDraftName) {
  $params = @{
    SourceDraft = $SourceDraft
    TimelineName = $it.srcTl
    NewDraftName = $targetDraftName
    AudioPath = $it.audioPath
    PreserveExistingAudioTracks = $true
  }
  if ($it.enSrtPath) { $params["SrtPath"] = $it.enSrtPath }
  if ($it.zhSrtPath) { $params["ZhSrtPath"] = $it.zhSrtPath }
  if ($it.titleText) { $params["TitleText"] = $it.titleText }
  if ($it.titleDurationSec) { $params["TitleDurationSec"] = [double]$it.titleDurationSec }
  if ($it.styleTheme) { $params["StyleTheme"] = $it.styleTheme }
  if ($MuteVideoClips) { $params["MuteVideoClips"] = $true }
  $global:LASTEXITCODE = 0
  & $skillScript @params | Out-Null
}

# 1. Build master draft skeleton from first timeline
$first = $items[0]
Invoke-SingleTimelineBuild -it $first -targetDraftName $MasterDraftName

$masterResDir = Join-Path $masterDir "Resources"
$masterTlDir  = Join-Path $masterDir "Timelines"

# Copy required CapCut metadata files from source draft
foreach ($f in @("attachment_editing.json", "draft.extra", "performance_opt_info.json")) {
  $sp = Join-Path $srcDir $f
  if (Test-Path $sp) { Copy-Item $sp (Join-Path $masterDir $f) -Force }
}

# Zero-space NTFS hard-link all root-level reverse cache .mp4 files from source draft
Get-ChildItem $srcDir -Filter "*.mp4" -File -ErrorAction SilentlyContinue | ForEach-Object {
  $dst = Join-Path $masterDir $_.Name
  if (-not (Test-Path $dst)) {
    New-Item -ItemType HardLink -Path $dst -Target $_.FullName | Out-Null
  }
}

# Remove initial auto-generated Timelines subfolder(s)
Get-ChildItem $masterTlDir -Directory | Remove-Item -Recurse -Force

function Patch-TimelineContent([string]$dcPath, [object]$it, [string]$tlId) {
  $raw = [System.IO.File]::ReadAllText($dcPath, [System.Text.Encoding]::UTF8)
  $dc = $raw | ConvertFrom-Json
  $dc.id = $tlId

  $tag = $it.tag
  $destVo = Join-Path $masterResDir "vo_${tag}.m4a"
  Copy-Item $it.audioPath $destVo -Force

  $voMatIds = New-Object System.Collections.Generic.HashSet[string]
  foreach ($a in $dc.materials.audios) {
    if ($a.name -match 'okge_voiceover|voiceover' -or $a.path -match 'okge_voiceover\.m4a|voiceover\.m4a') {
      $a.path = "$masterDirSlash/Resources/vo_${tag}.m4a"
      $a.name = "vo_${tag}.m4a"
      [void]$voMatIds.Add($a.id)
    }
  }
  if ($voMatIds.Count -eq 0) { throw "Voiceover audio material not found in $dcPath for $tag" }

  foreach ($tr in $dc.tracks) {
    if ($tr.type -eq "audio") {
      foreach ($seg in $tr.segments) {
        if ($voMatIds.Contains($seg.material_id)) {
          $seg.volume = 1.0
        } else {
          $seg.volume = $SfxVolume
        }
      }
    }
  }
  return ($dc | ConvertTo-Json -Depth 35 -Compress)
}

function Write-TimelineDir([string]$tlDir, [string]$jsonText) {
  New-Item -ItemType Directory -Force -Path $tlDir | Out-Null
  [System.IO.File]::WriteAllText((Join-Path $tlDir "draft_content.json"), $jsonText, $utf8NoBom)
  [System.IO.File]::WriteAllText((Join-Path $tlDir "draft_content.json.bak"), $jsonText, $utf8NoBom)
  [System.IO.File]::WriteAllText((Join-Path $tlDir "template-2.tmp"), $jsonText, $utf8NoBom)
  foreach ($f in @("attachment_editing.json", "attachment_pc_common.json", "draft.extra", "timeline_layout.json")) {
    $sp = Join-Path $masterDir $f
    if (Test-Path $sp) { Copy-Item $sp (Join-Path $tlDir $f) -Force }
  }
}

$nowUs = [int64]([DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()) * 1000
$projTimelines = New-Object System.Collections.Generic.List[object]

# Process timeline #1
$tl1Id = ([guid]::NewGuid().ToString().ToUpper())
$mainTlId = $tl1Id
$tl1Json = Patch-TimelineContent (Join-Path $masterDir "draft_content.json") $first $tl1Id
Write-TimelineDir (Join-Path $masterTlDir $tl1Id) $tl1Json
[System.IO.File]::WriteAllText((Join-Path $masterDir "draft_content.json"), $tl1Json, $utf8NoBom)
[System.IO.File]::WriteAllText((Join-Path $masterDir "draft_content.json.bak"), $tl1Json, $utf8NoBom)
[System.IO.File]::WriteAllText((Join-Path $masterDir "template-2.tmp"), $tl1Json, $utf8NoBom)
$oldVo = Join-Path $masterResDir "okge_voiceover.m4a"
if (Test-Path $oldVo) { Remove-Item $oldVo -Force }

$projTimelines.Add([PSCustomObject]@{ create_time=$nowUs; id=$tl1Id; is_marked_delete=$false; name=$first.newTl; update_time=$nowUs })
Write-Host "PACKED #1: $($first.newTl)"

# Process timelines #2..N via temporary drafts
$tmpNames = New-Object System.Collections.Generic.List[string]
for ($i = 1; $i -lt $items.Count; $i++) {
  $it = $items[$i]
  $tmpName = "_tmp_pack_$($it.tag)_$(Get-Random -Maximum 9999)"
  $tmpNames.Add($tmpName)
  $tmpDir = Join-Path $draftRoot $tmpName

  Invoke-SingleTimelineBuild -it $it -targetDraftName $tmpName
  $tlId = ([guid]::NewGuid().ToString().ToUpper())
  $tlJson = Patch-TimelineContent (Join-Path $tmpDir "draft_content.json") $it $tlId
  Write-TimelineDir (Join-Path $masterTlDir $tlId) $tlJson

  $tUs = $nowUs + ($i * 1000)
  $projTimelines.Add([PSCustomObject]@{ create_time=$tUs; id=$tlId; is_marked_delete=$false; name=$it.newTl; update_time=$tUs })
  Write-Host "PACKED #$($i+1): $($it.newTl)"
  Remove-Item -Recurse -Force $tmpDir
}

# Write BOTH Timelines\project.json AND project.json.bak
$projObj = [PSCustomObject]@{
  config = [PSCustomObject]@{ color_space=-1; hdr_vivid=$false; mixed_track_mode_on=$false; render_index_track_mode_on=$false; use_float_render=$false }
  create_time = $nowUs
  id = ([guid]::NewGuid().ToString().ToUpper())
  main_timeline_id = $mainTlId
  timelines = $projTimelines
  update_time = $nowUs
  version = 0
}
$projJson = $projObj | ConvertTo-Json -Depth 10 -Compress
[System.IO.File]::WriteAllText((Join-Path $masterTlDir "project.json"), $projJson, $utf8NoBom)
[System.IO.File]::WriteAllText((Join-Path $masterTlDir "project.json.bak"), $projJson, $utf8NoBom)

# Clean up temporary entries from root_meta_info.json
$appDataMeta = Join-Path $env:LOCALAPPDATA "CapCut\User Data\Projects\com.lveditor.draft\root_meta_info.json"
$metaPath = if (Test-Path $appDataMeta) { $appDataMeta } else { Join-Path $draftRoot "root_meta_info.json" }
if (Test-Path $metaPath) {
  $metaObj = [System.IO.File]::ReadAllText($metaPath, [System.Text.Encoding]::UTF8) | ConvertFrom-Json
  $metaObj.all_draft_store = @($metaObj.all_draft_store | Where-Object { $tmpNames -notcontains $_.draft_name })
  [System.IO.File]::WriteAllText($metaPath, ($metaObj | ConvertTo-Json -Depth 20 -Compress), $utf8NoBom)
}

Write-Host "VERIFYING MASTER DRAFT '$MasterDraftName' ($($projTimelines.Count) timelines)..."
foreach ($t in $projTimelines) {
  $dc = Get-Content -Raw -Encoding UTF8 (Join-Path $masterTlDir "$($t.id)\draft_content.json") | ConvertFrom-Json
  $auds = ($dc.materials.audios | ForEach-Object { "$($_.name)[exists=$(Test-Path $_.path)]" }) -join ", "
  $txtTracks = @($dc.tracks | Where-Object { $_.type -eq "text" } | ForEach-Object { "text($($_.segments.Count))" }) -join ", "
  Write-Host ("  OK {0} | id_match={1} | tracks=[{2}] | audios={3}" -f $t.name, ($dc.id -eq $t.id), $txtTracks, $auds)
}
