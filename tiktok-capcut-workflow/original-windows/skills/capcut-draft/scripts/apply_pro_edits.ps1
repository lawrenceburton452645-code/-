<#
.SYNOPSIS
  Applies pro CapCut Desktop native edits to an already-packed multi-timeline draft:
    1. Multi-segment cuts with pitch-preserved native speed ramping (speed + is_tone_modify=true)
    2. Smooth Anticipatory Keyframe Zoom (KFTypeScaleX + KFTypeScaleY with Bezier S-curve easing)
    3. Diverse local CapCut SFX beat injection (from sfx_catalog.json, rotating sounds per beat)

.PARAMETER DraftName
  Name of the target CapCut draft folder (NEVER pass an open/source draft).

.PARAMETER EditPlanJsonPath
  Path to a JSON array matching timelines in DraftName:
  [
    {
      "timelineName": "01_...",
      "cuts": [
        {
          "start": 0.2, "end": 4.5, "speed": 1.0,
          "zoom": { "from": 1.0, "to": 1.18, "startOffsetSec": 0.0, "endOffsetSec": 1.2 }
        }
      ],
      "sfx": [
        { "timeSec": 2.4, "category": "pain", "index": 0, "volume": 0.30 }
      ]
    }
  ]
#>
param(
  [Parameter(Mandatory=$true)][string]$DraftName,
  [Parameter(Mandatory=$true)][string]$EditPlanJsonPath
)

$ErrorActionPreference = "Stop"
$draftRoot = if ($env:CAPCUT_DRAFT_ROOT -and (Test-Path $env:CAPCUT_DRAFT_ROOT)) { $env:CAPCUT_DRAFT_ROOT } elseif (Test-Path "D:\CapCut Drafts") { "D:\CapCut Drafts" } else { Join-Path $env:LOCALAPPDATA "CapCut\User Data\Projects\com.lveditor.draft" }
$draftDir  = Join-Path $draftRoot $DraftName
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$sfxCatPath = Join-Path (Split-Path $PSScriptRoot -Parent) "sfx_catalog.json"

if (-not (Test-Path $draftDir)) { throw "Draft not found: $draftDir" }
if (-not (Test-Path $EditPlanJsonPath)) { throw "Edit plan JSON not found: $EditPlanJsonPath" }

$sfxCatalog = if (Test-Path $sfxCatPath) {
  [System.IO.File]::ReadAllText($sfxCatPath, [System.Text.Encoding]::UTF8) | ConvertFrom-Json
} else { $null }

$parsed = [System.IO.File]::ReadAllText($EditPlanJsonPath, [System.Text.Encoding]::UTF8) | ConvertFrom-Json
$plans = if ($parsed -is [System.Array]) { $parsed } else { @($parsed) }

$projPath = Join-Path $draftDir "Timelines\project.json"
$proj = [System.IO.File]::ReadAllText($projPath, [System.Text.Encoding]::UTF8) | ConvertFrom-Json

function New-GuidUpper { return [guid]::NewGuid().ToString().ToUpper() }
function DeepClone($obj) { return ($obj | ConvertTo-Json -Depth 30 -Compress | ConvertFrom-Json) }

function New-BezierScaleKeyframes([object]$zoom, [int64]$segDurUs) {
  $fromVal = if ($null -ne $zoom.from) { [double]$zoom.from } else { 1.0 }
  $toVal   = if ($null -ne $zoom.to)   { [double]$zoom.to }   else { 1.16 }
  $t0Us    = if ($null -ne $zoom.startOffsetSec) { [int64][Math]::Round([double]$zoom.startOffsetSec * 1000000.0) } else { 0L }
  $t1Us    = if ($null -ne $zoom.endOffsetSec)   { [int64][Math]::Round([double]$zoom.endOffsetSec * 1000000.0) }   else { [Math]::Min($segDurUs, $t0Us + 900000L) }
  $t0Us    = [Math]::Max(0L, [Math]::Min($t0Us, $segDurUs))
  $t1Us    = [Math]::Max($t0Us + 150000L, [Math]::Min($t1Us, $segDurUs))

  $list = @()
  foreach ($prop in @("KFTypeScaleX", "KFTypeScaleY")) {
    $kfs = @()
    # Anchor at 0s = fromVal if startOffsetSec > 0 so segment always begins cleanly un-zoomed
    if ($t0Us -gt 0L) {
      $kfs += [ordered]@{
        curveType = "Line"; graphID = ""; id = (New-GuidUpper); string_value = ""
        left_control  = [ordered]@{ x = -0.33; y = 0.0 }
        right_control = [ordered]@{ x = 0.33;  y = 0.0 }
        time_offset = 0L; values = @($fromVal)
      }
    }
    $kfs += [ordered]@{
      curveType = "Line"; graphID = ""; id = (New-GuidUpper); string_value = ""
      left_control  = [ordered]@{ x = -0.33; y = 0.0 }
      right_control = [ordered]@{ x = 0.33;  y = 0.0 }
      time_offset = $t0Us; values = @($fromVal)
    }
    $kfs += [ordered]@{
      curveType = "Line"; graphID = ""; id = (New-GuidUpper); string_value = ""
      left_control  = [ordered]@{ x = -0.33; y = 0.0 }
      right_control = [ordered]@{ x = 0.33;  y = 0.0 }
      time_offset = $t1Us; values = @($toVal)
    }
    # Optional hold keyframe before breathing smoothly back out to fromVal
    if ($null -ne $zoom.holdUntilSec) {
      $tHoldUs = [Math]::Min($segDurUs, [int64][Math]::Round([double]$zoom.holdUntilSec * 1000000.0))
      if ($tHoldUs -gt $t1Us) {
        $kfs += [ordered]@{
          curveType = "Line"; graphID = ""; id = (New-GuidUpper); string_value = ""
          left_control  = [ordered]@{ x = -0.33; y = 0.0 }
          right_control = [ordered]@{ x = 0.33;  y = 0.0 }
          time_offset = $tHoldUs; values = @($toVal)
        }
      }
    }
    if ($null -ne $zoom.returnOffsetSec) {
      $t2Us = [Math]::Min($segDurUs, [int64][Math]::Round([double]$zoom.returnOffsetSec * 1000000.0))
      $lastT = $kfs[$kfs.Count - 1].time_offset
      if ($t2Us -gt $lastT) {
        $kfs += [ordered]@{
          curveType = "Line"; graphID = ""; id = (New-GuidUpper); string_value = ""
          left_control  = [ordered]@{ x = -0.33; y = 0.0 }
          right_control = [ordered]@{ x = 0.33;  y = 0.0 }
          time_offset = $t2Us; values = @($fromVal)
        }
      }
    }
    $list += [ordered]@{
      id = (New-GuidUpper)
      keyframe_list = $kfs
      material_id = ""
      property_type = $prop
    }
  }
  return $list
}

$firstEditedDurUs = 0L
$matArrays = @("speeds","canvases","sound_channel_mappings","vocal_separations","placeholder_infos","material_animations","beats")

for ($pi = 0; $pi -lt $plans.Count; $pi++) {
  $plan = $plans[$pi]
  $tlMeta = $proj.timelines | Where-Object { $_.name -eq $plan.timelineName } | Select-Object -First 1
  if (-not $tlMeta) { throw "Timeline not found in project.json: $($plan.timelineName)" }

  $tlDir = Join-Path $draftDir ("Timelines\" + $tlMeta.id)
  $dcPath = Join-Path $tlDir "draft_content.json"
  $dc = [System.IO.File]::ReadAllText($dcPath, [System.Text.Encoding]::UTF8) | ConvertFrom-Json

  $cursorUs = [int64]$dc.duration

  # 1. Native Multi-Segment Cuts + Speed Ramping + Smooth Anticipatory Keyframe Zoom
  if ($plan.cuts -and $plan.cuts.Count -gt 0) {
    $vTrack = $dc.tracks | Where-Object { $_.type -eq 'video' } | Select-Object -First 1
    if (-not $vTrack -or $vTrack.segments.Count -lt 1) { throw "No video track in $($plan.timelineName)" }
    $tmplSeg = $vTrack.segments[0]
    $newSegs = New-Object System.Collections.ArrayList
    $cursorUs = 0L

    for ($si = 0; $si -lt $plan.cuts.Count; $si++) {
      $c = $plan.cuts[$si]
      $srcStartUs = [int64][Math]::Round([double]$c.start * 1000000.0)
      $srcEndUs   = [int64][Math]::Round([double]$c.end * 1000000.0)
      $spd        = if ($null -ne $c.speed -and [double]$c.speed -gt 0) { [double]$c.speed } else { 1.0 }
      $srcDurUs   = $srcEndUs - $srcStartUs
      $tgtDurUs   = [int64][Math]::Round($srcDurUs / $spd)

      $seg = DeepClone $tmplSeg
      if ($si -gt 0) {
        $seg.id = New-GuidUpper
        $newRefs = New-Object System.Collections.ArrayList
        foreach ($refId in $tmplSeg.extra_material_refs) {
          $clonedId = $refId
          foreach ($arrName in $matArrays) {
            if ($null -ne $dc.materials.$arrName) {
              $match = $dc.materials.$arrName | Where-Object { $_.id -eq $refId } | Select-Object -First 1
              if ($match) {
                $cloneMat = DeepClone $match
                $clonedId = New-GuidUpper
                $cloneMat.id = $clonedId
                if ($arrName -eq "speeds") { $cloneMat.speed = $spd; $cloneMat.mode = 0 }
                $dc.materials.$arrName = @($dc.materials.$arrName) + @($cloneMat)
                break
              }
            }
          }
          [void]$newRefs.Add($clonedId)
        }
        $seg.extra_material_refs = $newRefs.ToArray()
      } else {
        foreach ($refId in $seg.extra_material_refs) {
          $spMatch = $dc.materials.speeds | Where-Object { $_.id -eq $refId } | Select-Object -First 1
          if ($spMatch) { $spMatch.speed = $spd; $spMatch.mode = 0 }
        }
      }

      $seg.speed = $spd
      $seg.is_tone_modify = $true
      $seg.source_timerange.start = $srcStartUs
      $seg.source_timerange.duration = $srcDurUs
      $seg.target_timerange.start = $cursorUs
      $seg.target_timerange.duration = $tgtDurUs
      $seg.volume = if ($null -ne $c.volume) { [double]$c.volume } else { 1.0 }
      $seg.last_nonzero_volume = 1.0

      # Apply Smooth Anticipatory Keyframe Zoom if specified
      if ($null -ne $c.zoom) {
        $seg.common_keyframes = New-BezierScaleKeyframes -zoom $c.zoom -segDurUs $tgtDurUs
      } else {
        $seg.common_keyframes = @()
      }

      $cursorUs += $tgtDurUs
      [void]$newSegs.Add($seg)
    }

    $vTrack.segments = $newSegs.ToArray()
    $dc.duration = $cursorUs

    # Ensure existing audio doesn't extend past new duration
    foreach ($tr in $dc.tracks) {
      if ($tr.type -eq 'audio') {
        foreach ($aseg in $tr.segments) {
          $endA = [int64]$aseg.target_timerange.start + [int64]$aseg.target_timerange.duration
          if ($endA -gt $cursorUs) {
            $aseg.target_timerange.duration = [Math]::Max(0L, $cursorUs - [int64]$aseg.target_timerange.start)
            $aseg.source_timerange.duration = $aseg.target_timerange.duration
          }
        }
      }
    }
  }

  # 2. Native Diverse CapCut Local SFX Beat Injection
  $sfxCount = 0
  if ($plan.sfx -and $plan.sfx.Count -gt 0) {
    $sfxSegs = New-Object System.Collections.ArrayList
    $catCounters = @{}
    foreach ($ev in $plan.sfx) {
      $sfxPath = $null; $sfxName = "SFX"; $sfxDurUs = 800000L
      if ($ev.path -and (Test-Path $ev.path)) {
        $sfxPath = $ev.path -replace '\\', '/'
        $sfxName = if ($ev.name) { $ev.name } else { [System.IO.Path]::GetFileNameWithoutExtension($sfxPath) }
        if ($ev.durationUs) { $sfxDurUs = [int64]$ev.durationUs }
      } elseif ($ev.category -and $sfxCatalog -and $sfxCatalog.PSObject.Properties[$ev.category]) {
        $pool = @($sfxCatalog.($ev.category))
        if ($pool.Count -gt 0) {
          $pickIdx = if ($null -ne $ev.index) { [int]$ev.index % $pool.Count } else {
            if (-not $catCounters.ContainsKey($ev.category)) { $catCounters[$ev.category] = 0 }
            $p = $catCounters[$ev.category] % $pool.Count
            $catCounters[$ev.category]++
            $p
          }
          $chosen = $pool[$pickIdx]
          if (Test-Path $chosen.path) {
            $sfxPath  = $chosen.path -replace '\\', '/'
            $sfxName  = $chosen.name
            $sfxDurUs = [int64]$chosen.durationUs
          }
        }
      }
      if (-not $sfxPath) { continue }

      $tStartUs = [int64][Math]::Round([double]$ev.timeSec * 1000000.0)
      if ($tStartUs -ge $cursorUs) { continue }
      $clipDurUs = [Math]::Min($sfxDurUs, $cursorUs - $tStartUs)
      $vol = if ($null -ne $ev.volume) { [double]$ev.volume } else { 0.30 }

      $audMatId = New-GuidUpper; $spdId = New-GuidUpper; $phId = New-GuidUpper
      $btId = New-GuidUpper; $scId = New-GuidUpper; $vsId = New-GuidUpper

      $audMat = [ordered]@{
        id = $audMatId; unique_id = ([guid]::NewGuid().ToString("N")); type = "music"
        name = $sfxName; duration = $sfxDurUs; path = $sfxPath; category_name = "local"; wave_points = @()
        music_id = ""; app_id = 0; text_id = ""; tone_type = ""; source_platform = 0
        video_id = ""; effect_id = ""; resource_id = ""; third_resource_id = ""
        category_id = ""; intensifies_path = ""; formula_id = ""; check_flag = 1
        team_id = ""; local_material_id = ""; tone_speaker = ""; mock_tone_speaker = ""
        tone_effect_id = ""; tone_effect_name = ""; tone_platform = ""; cloned_model_type = ""
        tone_category_id = ""; tone_category_name = ""; tone_second_category_id = ""
        tone_second_category_name = ""; tone_emotion_name_key = ""; tone_emotion_style = ""
        tone_emotion_role = ""; tone_emotion_selection = ""; tone_emotion_scale = 0.0
        moyin_emotion = ""; request_id = ""; query = ""; search_id = ""; sound_separate_type = ""
        is_text_edit_overdub = $false; is_ugc = $false; is_ai_clone_tone = $false; is_ai_clone_tone_post = $false
        source_from = ""; copyright_limit_type = "none"; aigc_history_id = ""; aigc_item_id = ""
        music_source = ""; pgc_id = ""; pgc_name = ""
        similiar_music_info = [ordered]@{ original_song_id = ""; original_song_name = "" }
        ai_music_type = 0; ai_music_enter_from = ""; lyric_type = 0; tts_task_id = ""
        tts_generate_scene = ""; ai_music_generate_scene = 0
        tts_benefit_info = [ordered]@{ benefit_type = "none"; benefit_log_id = ""; benefit_log_extra = ""; benefit_amount = -1 }
        tts_language_info = $null; is_ai_generate_content = $false; aigc_audio_type = "none"; aigc_audio_generate_info = $null
      }

      $dc.materials.audios = @($dc.materials.audios) + @($audMat)
      $dc.materials.speeds = @($dc.materials.speeds) + @([ordered]@{ id = $spdId; type = "speed"; mode = 0; speed = 1.0; curve_speed = $null })
      $dc.materials.placeholder_infos = @($dc.materials.placeholder_infos) + @([ordered]@{ id = $phId; type = "placeholder_info"; meta_type = "none"; res_path = ""; res_text = ""; error_path = ""; error_text = "" })
      $dc.materials.beats = @($dc.materials.beats) + @([ordered]@{ id = $btId; type = "beats"; enable_ai_beats = $false; gear = 404; gear_count = 0; mode = 404; user_beats = @(); user_delete_ai_beats = $null; ai_beats = [ordered]@{ melody_url = ""; melody_path = ""; beats_url = ""; beats_path = ""; melody_percents = @(0.0); beat_speed_infos = @() } })
      $dc.materials.sound_channel_mappings = @($dc.materials.sound_channel_mappings) + @([ordered]@{ id = $scId; type = "none"; audio_channel_mapping = 0; is_config_open = $false })
      $dc.materials.vocal_separations = @($dc.materials.vocal_separations) + @([ordered]@{ id = $vsId; type = "vocal_separation"; choice = 0; removed_sounds = @(); time_range = $null; production_path = ""; final_algorithm = ""; enter_from = "" })

      $sfxSeg = [ordered]@{
        id = (New-GuidUpper)
        source_timerange = [ordered]@{ start = 0L; duration = $clipDurUs }
        target_timerange = [ordered]@{ start = $tStartUs; duration = $clipDurUs }
        render_timerange = [ordered]@{ start = 0L; duration = 0L }
        desc = ""; state = 0; speed = 1.0; is_loop = $false; is_tone_modify = $false; reverse = $false
        intensifies_audio = $false; cartoon = $false; volume = $vol; last_nonzero_volume = $vol
        clip = $null; uniform_scale = $null
        material_id = $audMatId
        extra_material_refs = @($spdId, $phId, $btId, $scId, $vsId)
        render_index = 0; keyframe_refs = @()
        enable_lut = $false; enable_adjust = $false; enable_hsl = $false; visible = $true; group_id = ""
        enable_color_curves = $true; enable_hsl_curves = $true; track_render_index = 2
        hdr_settings = $null; hdr_vivid_settings = $null; enable_color_wheels = $true
        track_attribute = 0; is_placeholder = $false; template_id = ""; enable_smart_color_adjust = $false
        template_scene = "default"; common_keyframes = @(); caption_info = $null
        responsive_layout = [ordered]@{ enable = $false; target_follow = ""; size_layout = 0; horizontal_pos_layout = 0; vertical_pos_layout = 0 }
        enable_color_match_adjust = $false; enable_color_correct_adjust = $false; enable_adjust_mask = $false
        raw_segment_id = ""; lyric_keyframes = $null; enable_video_mask = $true
        digital_human_template_group_id = ""; color_correct_alg_result = ""; source = "segmentsourcenormal"
        enable_mask_stroke = $false; enable_mask_shadow = $false; enable_color_adjust_pro = $false
        segment_color_tag = ""; lumi_occlusion = $null
      }
      [void]$sfxSegs.Add($sfxSeg)
      $sfxCount++
    }
    if ($sfxSegs.Count -gt 0) {
      $sfxTrack = [ordered]@{ attribute = 0; flag = 0; id = (New-GuidUpper); is_default_name = $true; name = ""; segments = $sfxSegs.ToArray(); type = "audio" }
      $dc.tracks = @($dc.tracks) + @($sfxTrack)
    }
  }

  $jsonOut = $dc | ConvertTo-Json -Depth 30 -Compress
  [System.IO.File]::WriteAllText($dcPath, $jsonOut, $utf8NoBom)
  Copy-Item $dcPath (Join-Path $tlDir "draft_content.json.bak") -Force

  if ($pi -eq 0) {
    $firstEditedDurUs = $cursorUs
    [System.IO.File]::WriteAllText((Join-Path $draftDir "draft_content.json"), $jsonOut, $utf8NoBom)
    Copy-Item (Join-Path $draftDir "draft_content.json") (Join-Path $draftDir "draft_content.json.bak") -Force
    Copy-Item (Join-Path $draftDir "draft_content.json") (Join-Path $draftDir "template-2.tmp") -Force
  }

  $kfSegCount = ($dc.tracks | Where-Object { $_.type -eq 'video' } | Select-Object -First 1).segments | Where-Object { $_.common_keyframes -and $_.common_keyframes.Count -gt 0 } | Measure-Object | Select-Object -ExpandProperty Count
  Write-Output ("PRO EDIT OK: $($plan.timelineName) | dur=$([Math]::Round($cursorUs/1000000.0,2))s | zoom_segs=$kfSegCount | sfx=$sfxCount")
}

$appDataMeta = Join-Path $env:LOCALAPPDATA "CapCut\User Data\Projects\com.lveditor.draft\root_meta_info.json"
$rootMetaPath = if (Test-Path $appDataMeta) { $appDataMeta } else { Join-Path $draftRoot "root_meta_info.json" }
if (Test-Path $rootMetaPath) {
  $rootMeta = [System.IO.File]::ReadAllText($rootMetaPath, [System.Text.Encoding]::UTF8) | ConvertFrom-Json
  foreach ($d in $rootMeta.all_draft_store) {
    if ($d.draft_name -eq $DraftName) { $d.tm_duration = $firstEditedDurUs }
  }
  [System.IO.File]::WriteAllText($rootMetaPath, ($rootMeta | ConvertTo-Json -Depth 20 -Compress), $utf8NoBom)
}
