param(
  [Parameter(Mandatory=$true)][string]$SourceDraft,
  [string]$TimelineName = "",
  [Parameter(Mandatory=$true)][string]$NewDraftName,
  [string]$AudioPath = "",
  [string]$SrtPath = "",
  [string]$ZhSrtPath = "",
  [string]$TitleText = "",
  [double]$TitleDurationSec = 3.5,
  [string]$StyleTheme = "classic_dark",
  [switch]$KeepOnlyMainVideoTrack,
  [switch]$MuteVideoClips,
  [double]$FirstClipVolume = -1.0,
  [switch]$PreserveExistingAudioTracks,
  [double]$AudioStartSec = 0.0,
  [switch]$NormalizeAudio
)

$ErrorActionPreference = "Stop"
$DraftRoot = if ($env:CAPCUT_DRAFT_ROOT -and (Test-Path $env:CAPCUT_DRAFT_ROOT)) { $env:CAPCUT_DRAFT_ROOT } elseif (Test-Path "D:\CapCut Drafts") { "D:\CapCut Drafts" } else { Join-Path $env:LOCALAPPDATA "CapCut\User Data\Projects\com.lveditor.draft" }
$DraftRootSlash = $DraftRoot -replace '\\', '/'
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function New-CapCutGuid {
  return ([guid]::NewGuid().ToString().ToUpper())
}

function Find-CapCutAppDir {
  $candidates = @("D:\CapCut", (Join-Path $env:LOCALAPPDATA "CapCut\Apps"))
  $found = @()
  foreach ($root in $candidates) {
    if (Test-Path $root) {
      $found += Get-ChildItem $root -Directory -ErrorAction SilentlyContinue | Where-Object { Test-Path (Join-Path $_.FullName "ffmpeg.exe") }
    }
  }
  $best = $found | Sort-Object LastWriteTime -Descending | Select-Object -First 1
  if ($best) { return $best.FullName }
  throw "CapCut application directory with ffmpeg.exe not found under D:\CapCut or $env:LOCALAPPDATA\CapCut\Apps"
}

function Get-AudioDurationUs([string]$ff, [string]$filePath) {
  $prevEAP = $ErrorActionPreference
  $ErrorActionPreference = "Continue"
  $info = (& $ff -hide_banner -i $filePath 2>&1 | ForEach-Object { $_.ToString() }) -join "`n"
  $ErrorActionPreference = $prevEAP
  if ($info -match 'Duration:\s*(\d+):(\d+):(\d+)\.(\d+)') {
    $h = [int]$Matches[1]; $m = [int]$Matches[2]; $s = [int]$Matches[3]
    $fracStr = $Matches[4].PadRight(6, '0').Substring(0, 6)
    $us = ([int64]($h * 3600 + $m * 60 + $s)) * 1000000 + [int64]$fracStr
    return $us
  }
  throw "Could not parse duration from ffmpeg output for: $filePath"
}

function Parse-SrtTimeToUs([string]$t) {
  if ($t -match '(\d+):(\d+):(\d+)[,\.](\d+)') {
    $h = [int]$Matches[1]; $m = [int]$Matches[2]; $s = [int]$Matches[3]
    $ms = [int]($Matches[4].PadRight(3, '0').Substring(0, 3))
    return (([int64]($h * 3600 + $m * 60 + $s)) * 1000 + $ms) * 1000
  }
  throw "Invalid SRT timestamp: $t"
}

function Parse-Srt([string]$path) {
  $raw = [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)
  $blocks = [regex]::Split($raw.Trim(), "(\r?\n){2,}")
  $items = New-Object System.Collections.Generic.List[object]
  foreach ($b in $blocks) {
    $lines = $b -split "\r?\n" | Where-Object { $_.Trim() -ne "" }
    if ($lines.Count -lt 2) { continue }
    $timeLineIdx = -1
    for ($i = 0; $i -lt $lines.Count; $i++) {
      if ($lines[$i] -match '-->') { $timeLineIdx = $i; break }
    }
    if ($timeLineIdx -lt 0) { continue }
    $parts = $lines[$timeLineIdx] -split '\s*-->\s*'
    $startUs = Parse-SrtTimeToUs $parts[0].Trim()
    $endUs   = Parse-SrtTimeToUs $parts[1].Trim()
    $text    = ($lines[($timeLineIdx + 1)..($lines.Count - 1)] -join "`n").Trim()
    if ($endUs -gt $startUs -and $text -ne "") {
      $items.Add([PSCustomObject]@{ start_us = $startUs; end_us = $endUs; dur_us = ($endUs - $startUs); text = $text })
    }
  }
  return $items
}

function Write-JsonNoBom([string]$path, $obj) {
  $json = $obj | ConvertTo-Json -Depth 30 -Compress
  [System.IO.File]::WriteAllText($path, $json, $Utf8NoBom)
}

$appDir = Find-CapCutAppDir
$ff = Join-Path $appDir "ffmpeg.exe"
$fontPath = (Join-Path $appDir "Resources\Font\SystemFont\en.ttf") -replace '\\', '/'
$zhFontPath = (Join-Path $appDir "Resources\Font\SystemFont\zh-hans.ttf") -replace '\\', '/'
if (-not (Test-Path ($zhFontPath -replace '/', '\'))) { $zhFontPath = $fontPath }

$srcDir = Join-Path $DraftRoot $SourceDraft
if (-not (Test-Path $srcDir)) { throw "Source draft not found: $srcDir" }

# Resolve source draft_content.json (either named timeline or root)
$srcContentPath = Join-Path $srcDir "draft_content.json"
$projFile = Join-Path $srcDir "Timelines\project.json"
if (-not [string]::IsNullOrWhiteSpace($TimelineName) -and (Test-Path $projFile)) {
  $proj = Get-Content -Raw -Encoding UTF8 $projFile | ConvertFrom-Json
  $matchTl = $proj.timelines | Where-Object { (-not $_.is_marked_delete) -and ($_.name -eq $TimelineName -or $_.id -eq $TimelineName) } | Select-Object -First 1
  if (-not $matchTl) { throw "Timeline '$TimelineName' not found in $projFile" }
  $srcContentPath = Join-Path $srcDir ("Timelines\" + $matchTl.id + "\draft_content.json")
}
if (-not (Test-Path $srcContentPath)) { throw "Source draft_content.json not found: $srcContentPath" }

# Create new standalone draft directory
$newDir = Join-Path $DraftRoot $NewDraftName
$newDirSlash = $newDir -replace '\\', '/'
if (Test-Path $newDir) {
  Remove-Item -Recurse -Force $newDir
}
New-Item -ItemType Directory -Force -Path $newDir | Out-Null
foreach ($sub in @("adjust_mask","common_attachment","matting","qr_upload","Resources","smart_crop","subdraft","Timelines","video")) {
  New-Item -ItemType Directory -Force -Path (Join-Path $newDir $sub) | Out-Null
}

# Copy lightweight metadata skeleton files (never copy .locked or huge temp videos)
foreach ($f in @("draft_agency_config.json","draft_biz_config.json","draft_cover.jpg","draft_settings","draft_virtual_store.json","key_value.json","timeline_layout.json","attachment_pc_common.json")) {
  $sp = Join-Path $srcDir $f
  if (Test-Path $sp) { Copy-Item $sp (Join-Path $newDir $f) -Force }
}

# Zero-space NTFS hard-link any placeholder-referenced cache files (e.g., reverse_path .mp4 caches) so CapCut opens instantly without re-rendering reverse playback
$rawSrcContent = [System.IO.File]::ReadAllText($srcContentPath, [System.Text.Encoding]::UTF8)
$phMatches = [regex]::Matches($rawSrcContent, '##_draftpath_placeholder_[^#]+_##/([^"\\]+)')
$phRels = $phMatches | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique
foreach ($rel in $phRels) {
  $relWin = $rel -replace '/', '\'
  $srcAsset = Join-Path $srcDir $relWin
  $dstAsset = Join-Path $newDir $relWin
  if ((Test-Path $srcAsset -PathType Leaf) -and (-not (Test-Path $dstAsset))) {
    $pDir = Split-Path $dstAsset -Parent
    if (-not (Test-Path $pDir)) { New-Item -ItemType Directory -Force -Path $pDir | Out-Null }
    try {
      New-Item -ItemType HardLink -Path $dstAsset -Target $srcAsset | Out-Null
    } catch {
      Copy-Item $srcAsset $dstAsset -Force
    }
  } elseif ((Test-Path $srcAsset -PathType Container) -and (-not (Test-Path $dstAsset))) {
    $pDir = Split-Path $dstAsset -Parent
    if (-not (Test-Path $pDir)) { New-Item -ItemType Directory -Force -Path $pDir | Out-Null }
    New-Item -ItemType Junction -Path $dstAsset -Target $srcAsset | Out-Null
  }
}

# Load source timeline JSON
$dc = Get-Content -Raw -Encoding UTF8 $srcContentPath | ConvertFrom-Json
$newDraftGuid = New-CapCutGuid
$newTimelineGuid = New-CapCutGuid
$nowUs = [int64]([DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds() * 1000)
$nowSec = [int64]([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())

$dc.id = $newTimelineGuid
$dc.name = $NewDraftName
$dc.create_time = $nowSec
$dc.update_time = $nowSec

# Keep only primary video track if requested
$newTracks = New-Object System.Collections.Generic.List[object]
$mainVideoTrack = $dc.tracks | Where-Object { $_.type -eq 'video' } | Select-Object -First 1
if ($KeepOnlyMainVideoTrack) {
  if ($mainVideoTrack) {
    if ($MuteVideoClips) {
      for ($si = 0; $si -lt $mainVideoTrack.segments.Count; $si++) {
        $mainVideoTrack.segments[$si].volume = if ($si -eq 0 -and $FirstClipVolume -ge 0.0) { $FirstClipVolume } else { 0.0 }
      }
    }
    $newTracks.Add($mainVideoTrack)
  }
} else {
  foreach ($tr in $dc.tracks) {
    if ($tr.type -eq 'video' -and $MuteVideoClips) {
      for ($si = 0; $si -lt $tr.segments.Count; $si++) {
        $tr.segments[$si].volume = if ($si -eq 0 -and $FirstClipVolume -ge 0.0) { $FirstClipVolume } else { 0.0 }
      }
    }
    if (-not [string]::IsNullOrWhiteSpace($AudioPath) -and (-not $PreserveExistingAudioTracks) -and $tr.type -eq 'audio') { continue }
    if (-not [string]::IsNullOrWhiteSpace($SrtPath) -and $tr.type -eq 'text') { continue }
    $newTracks.Add($tr)
  }
}

# Compute video duration from main track
$videoDurUs = [int64]$dc.duration
if ($mainVideoTrack -and $mainVideoTrack.segments.Count -gt 0) {
  $maxEnd = 0L
  foreach ($seg in $mainVideoTrack.segments) {
    $e = [int64]$seg.target_timerange.start + [int64]$seg.target_timerange.duration
    if ($e -gt $maxEnd) { $maxEnd = $e }
  }
  if ($maxEnd -gt 0) { $videoDurUs = $maxEnd }
}

# Ensure material arrays exist
foreach ($arrName in @("audios","texts","speeds","placeholder_infos","beats","sound_channel_mappings","vocal_separations","material_animations")) {
  if ($null -eq $dc.materials.$arrName) {
    $dc.materials | Add-Member -MemberType NoteProperty -Name $arrName -Value @() -Force
  }
}

# Inject Audio Track
$addedAudioPath = ""
$addedAudioSize = 0L
if (-not [string]::IsNullOrWhiteSpace($AudioPath)) {
  if (-not (Test-Path $AudioPath)) { throw "Audio file not found: $AudioPath" }
  $destAudio = Join-Path $newDir "Resources\okge_voiceover.m4a"
  $af = if ($NormalizeAudio) {
    "aformat=sample_rates=44100:channel_layouts=stereo,loudnorm=I=-16:TP=-1.5:LRA=11"
  } else {
    "aformat=sample_rates=44100:channel_layouts=stereo"
  }
  & $ff -y -hide_banner -loglevel error -i $AudioPath -vn -af $af -c:a aac -b:a 192k $destAudio
  if ($LASTEXITCODE -ne 0) { throw "ffmpeg failed preparing voiceover audio." }

  $audioStartUs = [int64][Math]::Round($AudioStartSec * 1000000.0)
  $audioDurUs = Get-AudioDurationUs $ff $destAudio
  $maxAvailUs = [Math]::Max(0L, ($videoDurUs - $audioStartUs))
  $clipDurUs = [Math]::Min($audioDurUs, $maxAvailUs)
  $addedAudioPath = $destAudio -replace '\\', '/'
  $addedAudioSize = (Get-Item $destAudio).Length

  $audMatId = New-CapCutGuid
  $spdId = New-CapCutGuid
  $phId  = New-CapCutGuid
  $btId  = New-CapCutGuid
  $scId  = New-CapCutGuid
  $vsId  = New-CapCutGuid

  $audMat = [ordered]@{
    id = $audMatId
    unique_id = ([guid]::NewGuid().ToString("N"))
    type = "extract_music"
    name = "okge_voiceover.m4a"
    duration = $audioDurUs
    path = $addedAudioPath
    category_name = "local"
    wave_points = @()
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

  $audSeg = [ordered]@{
    id = (New-CapCutGuid)
    source_timerange = [ordered]@{ start = 0L; duration = $clipDurUs }
    target_timerange = [ordered]@{ start = $audioStartUs; duration = $clipDurUs }
    render_timerange = [ordered]@{ start = 0L; duration = 0L }
    desc = ""; state = 0; speed = 1.0; is_loop = $false; is_tone_modify = $false; reverse = $false
    intensifies_audio = $false; cartoon = $false; volume = 1.0; last_nonzero_volume = 1.0
    clip = $null; uniform_scale = $null
    material_id = $audMatId
    extra_material_refs = @($spdId, $phId, $btId, $scId, $vsId)
    render_index = 0; keyframe_refs = @()
    enable_lut = $false; enable_adjust = $false; enable_hsl = $false; visible = $true; group_id = ""
    enable_color_curves = $true; enable_hsl_curves = $true; track_render_index = 1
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

  $audTrack = [ordered]@{
    attribute = 0; flag = 0; id = (New-CapCutGuid); is_default_name = $true; name = ""; segments = @($audSeg); type = "audio"
  }
  $newTracks.Add($audTrack)
}

# Helper to inject an independent native CapCut subtitle track from an SRT file
function Add-SubtitleTrackFromSrt {
  param(
    [string]$Path,
    [string]$Lang,
    [string]$TrackFontPath,
    [double[]]$RgbColor,
    [string]$HexColor,
    [double]$PosY,
    [double]$FontSize,
    [int]$BaseRenderIdx,
    [int]$TrackRenderIdx
  )
  if (-not (Test-Path $Path)) { throw "SRT file not found: $Path" }
  $captions = Parse-Srt $Path
  $textSegs = New-Object System.Collections.Generic.List[object]
  $newTexts = New-Object System.Collections.Generic.List[object]
  $newAnims = New-Object System.Collections.Generic.List[object]
  $groupId = "${Lang}_" + ([DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()) + "_" + (Get-Random -Maximum 9999)

  $ci = 0
  foreach ($cap in $captions) {
    $ci++
    $txtId = New-CapCutGuid
    $animId = New-CapCutGuid
    $txtLen = $cap.text.Length

    $contentObj = [ordered]@{
      styles = @(
        [ordered]@{
          fill = [ordered]@{ content = [ordered]@{ render_type = "solid"; solid = [ordered]@{ color = $RgbColor } } }
          strokes = @(
            [ordered]@{
              content = [ordered]@{ solid = [ordered]@{ color = @(0.0, 0.0, 0.0) } }
              width = 0.08
            }
          )
          font = [ordered]@{ id = ""; path = $TrackFontPath }
          range = @(0, $txtLen)
          size = $FontSize
          bold = $true
        }
      )
      text = $cap.text
    }
    $contentJson = $contentObj | ConvertTo-Json -Depth 10 -Compress

    $txtMat = [ordered]@{
      recognize_task_id = ""; id = $txtId; name = ""; recognize_text = $cap.text; recognize_model = ""; punc_model = ""
      type = "subtitle"; content = $contentJson; base_content = ""
      words = [ordered]@{ start_time = @(); end_time = @(); text = @() }
      current_words = [ordered]@{ start_time = @(); end_time = @(); text = @() }
      global_alpha = 1.0
      combo_info = [ordered]@{ text_templates = @() }
      caption_template_info = [ordered]@{ resource_id = ""; third_resource_id = ""; resource_name = ""; category_id = ""; category_name = ""; effect_id = ""; request_id = ""; path = ""; is_new = $false; source_platform = 0 }
      layer_weight = 1; letter_spacing = 0.0; text_curve = $null; text_loop_on_path = $false; offset_on_path = 0.0
      enable_path_typesetting = $false; text_exceeds_path_process_type = 0; text_typesetting_paths = $null
      text_typesetting_paths_file = ""; text_typesetting_path_index = 0; line_spacing = 0.02
      has_shadow = $true; shadow_color = "#000000"; shadow_alpha = 0.65; shadow_smoothing = 0.45; shadow_distance = 4.0
      shadow_point = [ordered]@{ x = 0.6363961030678928; y = -0.6363961030678928 }; shadow_angle = -45.0
      shadow_thickness_projection_enable = $false; shadow_thickness_projection_angle = 0.0; shadow_thickness_projection_distance = 0.0
      border_alpha = 1.0; border_color = "#000000"; border_width = 0.08; border_mode = 0; style_name = ""
      text_color = $HexColor; text_alpha = 1.0; font_name = ""; font_title = "none"; font_size = $FontSize
      font_path = $TrackFontPath; font_id = ""; font_resource_id = ""; initial_scale = 1.0; font_url = ""
      typesetting = 0; alignment = 1; line_feed = 1; use_effect_default_color = $true; is_rich_text = $false
      shape_clip_x = $false; shape_clip_y = $false; ktv_color = ""; text_to_audio_ids = @()
      bold_width = 0.0; italic_degree = 0; underline = $false; underline_width = 0.05; underline_offset = 0.22
      sub_type = 5; check_flag = 7; text_size = 30; font_category_name = ""; font_source_platform = 0
      font_third_resource_id = ""; font_category_id = ""; add_type = 0; operation_type = 0; recognize_type = 0; fonts = @()
      background_color = ""; background_alpha = 1.0; background_style = 0; background_round_radius = 0.0
      background_width = 0.14; background_height = 0.14; background_vertical_offset = 0.0; background_horizontal_offset = 0.0; background_fill = ""
      single_char_bg_enable = $false; single_char_bg_color = ""; single_char_bg_alpha = 1.0; single_char_bg_round_radius = 0.3
      single_char_bg_width = 0.0; single_char_bg_height = 0.0; single_char_bg_vertical_offset = 0.0; single_char_bg_horizontal_offset = 0.0
      font_team_id = ""; tts_auto_update = $false; text_preset_resource_id = ""; group_id = $groupId
      preset_id = ""; preset_name = ""; preset_category = ""; preset_category_id = ""; preset_index = 0
      preset_has_set_alignment = $false; force_apply_line_max_width = $false; language = $Lang
      relevance_segment = @(); original_size = @(); fixed_width = -1.0; fixed_height = -1.0
      autoAdaptCanvasEnabled = $false; line_max_width = 0.82; oneline_cutoff = $false; cutoff_postfix = ""
      subtitle_template_original_fontsize = 0.0; subtitle_keywords = $null; inner_padding = -1.0
      multi_language_current = "none"; source_from = ""; is_lyric_effect = $false; lyric_group_id = ""
    }
    $newTexts.Add($txtMat)
    $newAnims.Add([ordered]@{ id = $animId; type = "sticker_animation"; animations = @(); multi_language_current = "none" })

    $txtSeg = [ordered]@{
      id = (New-CapCutGuid)
      source_timerange = $null
      target_timerange = [ordered]@{ start = [int64]$cap.start_us; duration = [int64]$cap.dur_us }
      render_timerange = [ordered]@{ start = 0L; duration = 0L }
      desc = ""; state = 0; speed = 1.0; is_loop = $false; is_tone_modify = $false; reverse = $false
      intensifies_audio = $false; cartoon = $false; volume = 1.0; last_nonzero_volume = 1.0
      clip = [ordered]@{
        scale = [ordered]@{ x = 1.0; y = 1.0 }
        rotation = 0.0; rotation3d = @()
        transform = [ordered]@{ x = 0.0; y = $PosY }
        flip = [ordered]@{ vertical = $false; horizontal = $false }
        alpha = 1.0
      }
      uniform_scale = [ordered]@{ on = $true; value = 1.0 }
      material_id = $txtId
      extra_material_refs = @($animId)
      render_index = ($BaseRenderIdx + $ci)
      keyframe_refs = @()
      enable_lut = $false; enable_adjust = $false; enable_hsl = $false; visible = $true; group_id = ""
      enable_color_curves = $true; enable_hsl_curves = $true; track_render_index = $TrackRenderIdx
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
    $textSegs.Add($txtSeg)
  }

  $dc.materials.texts = @($dc.materials.texts) + $newTexts.ToArray()
  $dc.materials.material_animations = @($dc.materials.material_animations) + $newAnims.ToArray()
  $txtTrack = [ordered]@{
    attribute = 0; flag = 0; id = (New-CapCutGuid); is_default_name = $true; name = ""; segments = $textSegs.ToArray(); type = "text"
  }
  $newTracks.Add($txtTrack)
  return $textSegs.Count
}

# Resolve Style Theme Palette (rotatable Title + EN + non-colliding ZH colors)
$themes = @{
  "classic_dark" = @{
    enRgb = @(1.0, 1.0, 1.0); enHex = "#FFFFFF"
    zhRgb = @(1.0, 0.886, 0.290); zhHex = "#FFE24A"
    tRgb  = @(1.0, 1.0, 1.0); tHex = "#FFFFFF"; tStrokeRgb = @(0.0, 0.0, 0.0); tStrokeHex = "#000000"
    tBgHex = "#000000"; tBgAlpha = 0.72
  }
  "vivid_yellow" = @{
    enRgb = @(1.0, 1.0, 1.0); enHex = "#FFFFFF"
    zhRgb = @(0.486, 0.910, 1.0); zhHex = "#7CE8FF"
    tRgb  = @(0.05, 0.05, 0.05); tHex = "#0D0D0D"; tStrokeRgb = @(1.0, 0.886, 0.290); tStrokeHex = "#FFE24A"
    tBgHex = "#FFE24A"; tBgAlpha = 0.95
  }
  "clean_white" = @{
    enRgb = @(1.0, 0.886, 0.290); enHex = "#FFE24A"
    zhRgb = @(1.0, 1.0, 1.0); zhHex = "#FFFFFF"
    tRgb  = @(0.07, 0.07, 0.07); tHex = "#121212"; tStrokeRgb = @(1.0, 1.0, 1.0); tStrokeHex = "#FFFFFF"
    tBgHex = "#FFFFFF"; tBgAlpha = 0.93
  }
  "electric_blue" = @{
    enRgb = @(1.0, 0.941, 0.471); enHex = "#FFF078"
    zhRgb = @(1.0, 1.0, 1.0); zhHex = "#FFFFFF"
    tRgb  = @(1.0, 1.0, 1.0); tHex = "#FFFFFF"; tStrokeRgb = @(0.0, 0.0, 0.0); tStrokeHex = "#000000"
    tBgHex = "#005CE6"; tBgAlpha = 0.90
  }
  "alert_red" = @{
    enRgb = @(1.0, 1.0, 1.0); enHex = "#FFFFFF"
    zhRgb = @(1.0, 0.886, 0.290); zhHex = "#FFE24A"
    tRgb  = @(1.0, 1.0, 1.0); tHex = "#FFFFFF"; tStrokeRgb = @(0.0, 0.0, 0.0); tStrokeHex = "#000000"
    tBgHex = "#D92027"; tBgAlpha = 0.92
  }
}
$pal = if ($themes.ContainsKey($StyleTheme)) { $themes[$StyleTheme] } else { $themes["classic_dark"] }

# Inject Native Subtitle Tracks from SRT (English upper + optional Chinese lower on independent track)
$captionCount = 0
$hasZh = -not [string]::IsNullOrWhiteSpace($ZhSrtPath)
if (-not [string]::IsNullOrWhiteSpace($SrtPath)) {
  $enY = if ($hasZh) { -0.56 } else { -0.60 }
  $captionCount += Add-SubtitleTrackFromSrt -Path $SrtPath -Lang "en-US" -TrackFontPath $fontPath -RgbColor $pal.enRgb -HexColor $pal.enHex -PosY $enY -FontSize 8.0 -BaseRenderIdx 14000 -TrackRenderIdx 2
}
if ($hasZh) {
  $captionCount += Add-SubtitleTrackFromSrt -Path $ZhSrtPath -Lang "zh-CN" -TrackFontPath $zhFontPath -RgbColor $pal.zhRgb -HexColor $pal.zhHex -PosY -0.73 -FontSize 7.5 -BaseRenderIdx 15000 -TrackRenderIdx 3
}

# Inject Independent Hook Video Title Track (0 to TitleDurationSec, upper safe zone y=+0.58)
if (-not [string]::IsNullOrWhiteSpace($TitleText)) {
  $titleId = New-CapCutGuid
  $titleAnimId = New-CapCutGuid
  $titleDurUs = [Math]::Min($videoDurUs, [int64]([Math]::Round($TitleDurationSec * 1000000.0)))

  # Auto-wrap long single-line titles into 2 balanced lines so they fit cleanly in 9:16 safe zone
  $wrappedTitle = $TitleText.Trim()
  if (($wrappedTitle -notmatch "`n") -and ($wrappedTitle.Length -gt 20)) {
    $words = $wrappedTitle -split '\s+'
    if ($words.Count -ge 3) {
      $bestSplit = 1
      $bestDiff = 999
      for ($wi = 1; $wi -lt $words.Count; $wi++) {
        $l1 = ($words[0..($wi - 1)] -join ' ')
        $l2 = ($words[$wi..($words.Count - 1)] -join ' ')
        $diff = [Math]::Abs($l1.Length - $l2.Length)
        if ($diff -lt $bestDiff) { $bestDiff = $diff; $bestSplit = $wi }
      }
      $wrappedTitle = (($words[0..($bestSplit - 1)] -join ' ') + "`n" + ($words[$bestSplit..($words.Count - 1)] -join ' '))
    }
  }
  $tLen = $wrappedTitle.Length

  $tContentObj = [ordered]@{
    styles = @(
      [ordered]@{
        fill = [ordered]@{ content = [ordered]@{ render_type = "solid"; solid = [ordered]@{ color = $pal.tRgb } } }
        strokes = @(
          [ordered]@{
            content = [ordered]@{ solid = [ordered]@{ color = $pal.tStrokeRgb } }
            width = 0.08
          }
        )
        font = [ordered]@{ id = ""; path = $fontPath }
        range = @(0, $tLen)
        size = 9.0
        bold = $true
      }
    )
    text = $wrappedTitle
  }
  $tContentJson = $tContentObj | ConvertTo-Json -Depth 10 -Compress

  $tMat = [ordered]@{
    recognize_task_id = ""; id = $titleId; name = "HookTitle"; recognize_text = $wrappedTitle; recognize_model = ""; punc_model = ""
    type = "text"; content = $tContentJson; base_content = ""
    words = [ordered]@{ start_time = @(); end_time = @(); text = @() }
    current_words = [ordered]@{ start_time = @(); end_time = @(); text = @() }
    global_alpha = 1.0
    combo_info = [ordered]@{ text_templates = @() }
    caption_template_info = [ordered]@{ resource_id = ""; third_resource_id = ""; resource_name = ""; category_id = ""; category_name = ""; effect_id = ""; request_id = ""; path = ""; is_new = $false; source_platform = 0 }
    layer_weight = 1; letter_spacing = 0.0; text_curve = $null; text_loop_on_path = $false; offset_on_path = 0.0
    enable_path_typesetting = $false; text_exceeds_path_process_type = 0; text_typesetting_paths = $null
    text_typesetting_paths_file = ""; text_typesetting_path_index = 0; line_spacing = 0.08
    has_shadow = $true; shadow_color = "#000000"; shadow_alpha = 0.70; shadow_smoothing = 0.45; shadow_distance = 5.0
    shadow_point = [ordered]@{ x = 0.6363961030678928; y = -0.6363961030678928 }; shadow_angle = -45.0
    shadow_thickness_projection_enable = $false; shadow_thickness_projection_angle = 0.0; shadow_thickness_projection_distance = 0.0
    border_alpha = 1.0; border_color = $pal.tStrokeHex; border_width = 0.08; border_mode = 0; style_name = ""
    text_color = $pal.tHex; text_alpha = 1.0; font_name = ""; font_title = "none"; font_size = 9.0
    font_path = $fontPath; font_id = ""; font_resource_id = ""; initial_scale = 1.0; font_url = ""
    typesetting = 0; alignment = 1; line_feed = 1; use_effect_default_color = $true; is_rich_text = $false
    shape_clip_x = $false; shape_clip_y = $false; ktv_color = ""; text_to_audio_ids = @()
    bold_width = 0.0; italic_degree = 0; underline = $false; underline_width = 0.05; underline_offset = 0.22
    sub_type = 0; check_flag = 7; text_size = 30; font_category_name = ""; font_source_platform = 0
    font_third_resource_id = ""; font_category_id = ""; add_type = 0; operation_type = 0; recognize_type = 0; fonts = @()
    background_color = $pal.tBgHex; background_alpha = $pal.tBgAlpha; background_style = 1; background_round_radius = 0.25
    background_width = 0.14; background_height = 0.14; background_vertical_offset = 0.0; background_horizontal_offset = 0.0; background_fill = ""
    single_char_bg_enable = $false; single_char_bg_color = ""; single_char_bg_alpha = 1.0; single_char_bg_round_radius = 0.3
    single_char_bg_width = 0.0; single_char_bg_height = 0.0; single_char_bg_vertical_offset = 0.0; single_char_bg_horizontal_offset = 0.0
    font_team_id = ""; tts_auto_update = $false; text_preset_resource_id = ""; group_id = ""
    preset_id = ""; preset_name = ""; preset_category = ""; preset_category_id = ""; preset_index = 0
    preset_has_set_alignment = $false; force_apply_line_max_width = $true; language = "en-US"
    relevance_segment = @(); original_size = @(); fixed_width = -1.0; fixed_height = -1.0
    autoAdaptCanvasEnabled = $false; line_max_width = 0.82; oneline_cutoff = $false; cutoff_postfix = ""
    subtitle_template_original_fontsize = 0.0; subtitle_keywords = $null; inner_padding = -1.0
    multi_language_current = "none"; source_from = ""; is_lyric_effect = $false; lyric_group_id = ""
  }

  $tSeg = [ordered]@{
    id = (New-CapCutGuid)
    source_timerange = $null
    target_timerange = [ordered]@{ start = 0L; duration = [int64]$titleDurUs }
    render_timerange = [ordered]@{ start = 0L; duration = 0L }
    desc = ""; state = 0; speed = 1.0; is_loop = $false; is_tone_modify = $false; reverse = $false
    intensifies_audio = $false; cartoon = $false; volume = 1.0; last_nonzero_volume = 1.0
    clip = [ordered]@{
      scale = [ordered]@{ x = 1.0; y = 1.0 }
      rotation = 0.0; rotation3d = @()
      transform = [ordered]@{ x = 0.0; y = 0.58 }
      flip = [ordered]@{ vertical = $false; horizontal = $false }
      alpha = 1.0
    }
    uniform_scale = [ordered]@{ on = $true; value = 1.0 }
    material_id = $titleId
    extra_material_refs = @($titleAnimId)
    render_index = 16001
    keyframe_refs = @()
    enable_lut = $false; enable_adjust = $false; enable_hsl = $false; visible = $true; group_id = ""
    enable_color_curves = $true; enable_hsl_curves = $true; track_render_index = 4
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

  $dc.materials.texts = @($dc.materials.texts) + @($tMat)
  $dc.materials.material_animations = @($dc.materials.material_animations) + @([ordered]@{ id = $titleAnimId; type = "sticker_animation"; animations = @(); multi_language_current = "none" })
  $newTracks.Add([ordered]@{ attribute = 0; flag = 0; id = (New-CapCutGuid); is_default_name = $true; name = ""; segments = @($tSeg); type = "text" })
}

$dc.tracks = $newTracks.ToArray()
$dc.duration = $videoDurUs

# Write root draft_content.json + backups + Timelines/<newTimelineGuid>/draft_content.json + Timelines/project.json
$outContent = Join-Path $newDir "draft_content.json"
Write-JsonNoBom $outContent $dc
Copy-Item $outContent (Join-Path $newDir "draft_content.json.bak") -Force
Copy-Item $outContent (Join-Path $newDir "template-2.tmp") -Force

$tlSubDir = Join-Path $newDir ("Timelines\" + $newTimelineGuid)
New-Item -ItemType Directory -Force -Path $tlSubDir | Out-Null
Copy-Item $outContent (Join-Path $tlSubDir "draft_content.json") -Force
Copy-Item $outContent (Join-Path $tlSubDir "draft_content.json.bak") -Force
if (Test-Path (Join-Path $newDir "timeline_layout.json")) {
  Copy-Item (Join-Path $newDir "timeline_layout.json") (Join-Path $tlSubDir "timeline_layout.json") -Force
}

$projObj = [ordered]@{
  config = [ordered]@{ color_space = -1; hdr_vivid = $false; mixed_track_mode_on = $false; render_index_track_mode_on = $false; use_float_render = $false }
  create_time = $nowUs
  id = (New-CapCutGuid)
  main_timeline_id = $newTimelineGuid
  timelines = @(
    [ordered]@{ create_time = $nowUs; id = $newTimelineGuid; is_marked_delete = $false; name = "Timeline 01"; update_time = $nowUs }
  )
  update_time = $nowUs
  version = 0
}
Write-JsonNoBom (Join-Path $newDir "Timelines\project.json") $projObj
Copy-Item (Join-Path $newDir "Timelines\project.json") (Join-Path $newDir "Timelines\project.json.bak") -Force

# Update draft_meta_info.json
$srcMetaPath = Join-Path $srcDir "draft_meta_info.json"
$meta = Get-Content -Raw -Encoding UTF8 $srcMetaPath | ConvertFrom-Json
$meta.draft_id = $newDraftGuid
$meta.draft_name = $NewDraftName
$meta.draft_fold_path = $newDirSlash
$meta.draft_root_path = $DraftRootSlash
$meta.tm_draft_create = $nowUs
$meta.tm_draft_modified = $nowUs
$meta.tm_duration = $videoDurUs
if ($meta.PSObject.Properties.Name -contains "draft_timeline_materials_size") {
  $meta.draft_timeline_materials_size = $addedAudioSize
}
Write-JsonNoBom (Join-Path $newDir "draft_meta_info.json") $meta

# Register in root_meta_info.json (with safety backup)
$appDataMeta = Join-Path $env:LOCALAPPDATA "CapCut\User Data\Projects\com.lveditor.draft\root_meta_info.json"
$rootMetaPath = if (Test-Path $appDataMeta) { $appDataMeta } else { Join-Path $DraftRoot "root_meta_info.json" }
if (Test-Path $rootMetaPath) {
  Copy-Item $rootMetaPath ($rootMetaPath + ".bak_agy") -Force
  $rm = Get-Content -Raw -Encoding UTF8 $rootMetaPath | ConvertFrom-Json
  $coverPath = if (Test-Path (Join-Path $newDir "draft_cover.jpg")) { "$newDirSlash\draft_cover.jpg" } else { "" }

  $newEntry = [ordered]@{
    cloud_draft_cover = $false; cloud_draft_sync = $false; draft_cloud_last_action_download = $false
    draft_cloud_purchase_info = ""; draft_cloud_template_id = ""; draft_cloud_tutorial_info = ""
    draft_cloud_videocut_purchase_info = ""
    draft_cover = $coverPath
    draft_fold_path = $newDirSlash
    draft_id = $newDraftGuid
    draft_is_ai_shorts = $false; draft_is_cloud_temp_draft = $false; draft_is_infinite_canvas_draft = $false
    draft_is_invisible = $false; draft_is_pippit_draft = $false; draft_is_web_article_video = $false
    draft_json_file = "$newDirSlash\draft_content.json"
    draft_name = $NewDraftName
    draft_new_version = "195.0.0"
    draft_root_path = $DraftRootSlash
    draft_timeline_materials_size = $addedAudioSize
    draft_type = ""; draft_web_article_video_enter_from = ""
    pippit_avatar_url = ""; pippit_extra_info = ""; pippit_id = ""; pippit_user_name = ""
    streaming_edit_draft_ready = $true
    tm_draft_cloud_completed = ""; tm_draft_cloud_entry_id = -1; tm_draft_cloud_modified = 0
    tm_draft_cloud_parent_entry_id = -1; tm_draft_cloud_space_id = -1; tm_draft_cloud_user_id = -1
    tm_draft_create = $nowUs
    tm_draft_modified = $nowUs
    tm_draft_removed = 0
    tm_duration = $videoDurUs
  }

  $existing = @($rm.all_draft_store | Where-Object { $_.draft_fold_path -ne $newDirSlash -and $_.draft_name -ne $NewDraftName })
  $rm.all_draft_store = @($newEntry) + $existing
  Write-JsonNoBom $rootMetaPath $rm
}

Write-Output "SUCCESS: Created CapCut draft '$NewDraftName'"
Write-Output "  Path     : $newDir"
Write-Output "  Duration : $([math]::Round($videoDurUs / 1000000.0, 3))s"
Write-Output "  Tracks   : $($dc.tracks.Count) (video + audio=$([bool]$addedAudioPath) + captions=$captionCount)"
