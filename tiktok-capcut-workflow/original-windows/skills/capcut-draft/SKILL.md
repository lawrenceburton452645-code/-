---
name: capcut-draft
description: >-
  Read, inspect, and create editable CapCut Desktop drafts (video, voiceover audio, and native subtitle tracks)
  and perform lossless video/audio muxing using CapCut's bundled ffmpeg on this Windows machine.
  Use this skill whenever the user mentions CapCut, CapCut drafts, timelines, putting voiceover/captions
  into CapCut, or creating a new editable CapCut project version.
---

# CapCut Desktop Draft & Video Workflow (Local Windows)

This skill provides reliable, zero-dependency automation for the user's local CapCut Desktop installation across all sessions.

## Local Environment Paths

- **CapCut Drafts Root**: `D:\CapCut Drafts` (overrideable via `$env:CAPCUT_DRAFT_ROOT`; fallback: `C:\Users\杨\AppData\Local\CapCut\User Data\Projects\com.lveditor.draft`)
- **Global Draft Index**: `C:\Users\杨\AppData\Local\CapCut\User Data\Projects\com.lveditor.draft\root_meta_info.json`
- **CapCut Bundled FFmpeg & Fonts**: Dynamically resolve newest `ffmpeg.exe` under `D:\CapCut\*\ffmpeg.exe` (fallback: `C:\Users\杨\AppData\Local\CapCut\Apps\*\ffmpeg.exe`, `JianyingPro\Apps\*\ffmpeg.exe`, or `PATH`).

## Available Scripts

All scripts live in `./scripts/` next to this `SKILL.md`:

1. **Inspect drafts & multi-timelines**:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\杨\.gemini\config\skills\capcut-draft\scripts\list_drafts.ps1" [-DraftName "1129 (3)"]
   ```
   Lists drafts sorted by last modified time. When `-DraftName` is given, lists all timelines in `Timelines\project.json`, their durations, and tracks/clips.

2. **Create a new editable CapCut draft from an existing timeline + audio + dual-track EN/ZH SRT captions**:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\杨\.gemini\config\skills\capcut-draft\scripts\create_draft_from_timeline.ps1" `
     -SourceDraft "1211 (1)" `
     -TimelineName "时间线01" `
     -NewDraftName "1211 (1) - 配音版" `
     -AudioPath "C:\path\to\voiceover.m4a" `
     -SrtPath "C:\path\to\captions_en.srt" `
     -ZhSrtPath "C:\path\to\captions_zh.srt" `
     -PreserveExistingAudioTracks
   ```
   - Safely clones only the selected timeline into a brand-new standalone draft folder (never modifies the original draft).
   - Optionally converts/normalizes audio to `-16 LUFS` stereo `.m4a` stored inside `<NewDraft>\Resources\` so references never break.
   - Injects a native CapCut audio track, **TWO independent native editable subtitle tracks** (Track 1: upper English `en.ttf` at `y = -0.56`; Track 2: lower Chinese `zh-hans.ttf` at `y = -0.73`), and an optional **independent Hook Title track** (`-TitleText "..."` `-TitleDurationSec 3.5`, auto-wrapped to 2 balanced lines at `size=9.0`, `line_max_width=0.82` in upper safe zone `y = +0.58`). Supports rotatable `-StyleTheme` palettes (`classic_dark`, `vivid_yellow`, `clean_white`, `electric_blue`, `alert_red`) so BOTH Title and EN/ZH Subtitle colors rotate harmoniously without colliding (also via `styleTheme` in `pack_master_draft.ps1` manifest JSON).
   - Backs up `root_meta_info.json` (`root_meta_info.json.bak_agy`) and prepends the new draft entry so it appears at the top of CapCut's home screen.

3. **Lossless MP4 muxing with loudness normalization**:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\杨\.gemini\config\skills\capcut-draft\scripts\mux_video.ps1" `
     -VideoPath "C:\path\to\input.mp4" `
     -AudioPath "C:\path\to\voiceover.mp3" `
     -OutputPath "C:\path\to\output.mp4"
   ```

4. **Render a fast 480p preview directly from any CapCut timeline** *(so the user never needs to manually export 480p MP4s)*:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\杨\.gemini\config\skills\capcut-draft\scripts\render_timeline_preview.ps1" `
     -DraftName "今日剪辑成品14条草稿" `
     -TimelineName "时间线05" `
     -OutputPath "C:\path\to\preview_480p.mp4"
   ```
   Reads the timeline's video segments (including `source_timerange`, speed, and cached `reverse_path`) and renders a fast 480p proxy MP4 so the agent can inspect every frame directly via `read_file`.

5. **Burn visible bilingual subtitles (English + Chinese) onto a standalone MP4** *(ONLY when the user explicitly requests a standalone preview MP4 — NOT needed for standard CapCut draft deliveries)*:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\杨\.gemini\config\skills\capcut-draft\scripts\burn_bilingual_subtitles.ps1" `
     -VideoPath "C:\path\to\input.mp4" `
     -BilingualSrtPath "C:\path\to\bilingual.srt" `
     -OutputPath "C:\path\to\output_bilingual.mp4"
   ```
   - Input SRT has English on line 1 and Chinese translation on line 2 per block.
   - Renders crisp anti-aliased bilingual overlays (bold white English top + bold yellow Microsoft YaHei Chinese bottom on a rounded dark pill) and encodes with `h264_mf` + lossless `-c:a copy`.

6. **Pack multiple timelines into ONE verified multi-timeline CapCut draft** *(RECOMMENDED FOR ALL BATCHES)*:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\杨\.gemini\config\skills\capcut-draft\scripts\pack_master_draft.ps1" `
     -SourceDraft "1211 (1)" `
     -MasterDraftName "1211 (1) - 3爆款音色双轨中英字幕合集" `
     -ManifestJsonPath "C:\path\to\manifest.json"
   ```
   Handles `dc.id == tlId`, `project.json` + `.bak`, `template-2.tmp`, `draft.extra`, `attachment_editing.json`, zero-space NTFS hard-linked root `.mp4` reverse caches, unique `Resources/vo_<tag>.m4a`, preserved original video audio, SFX lowered to `0.28`, dual-track EN+ZH native subtitles, and automated verification.

7. **Apply Pro Native Edits (Speed Ramping + Smooth Anticipatory Keyframe Zoom + Diverse Local CapCut SFX)**:
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\杨\.gemini\config\skills\capcut-draft\scripts\apply_pro_edits.ps1" `
     -DraftName "1215 (1) - 完整流程升级版" `
     -EditPlanJsonPath "C:\path\to\edit_plan.json"
   ```
   - Splits raw timelines into native editable CapCut segments with pitch-preserved speed ramping (`speed: 1.4–1.6` for slow pull/positioning actions, `1.0` for pain-point fails, top-window readings, and outro; `is_tone_modify = true`, `volume = 1.0`).
   - Injects **Smooth Breathing-Room Keyframe Zoom** (`KFTypeScaleX` + `KFTypeScaleY` with smooth `Bezier` S-curve easing): **selectively** on only **2–3 peak focal moments** per ~35s video (leaving surrounding clips at clean `1.0x` for breathing room!). Always starts from `1.0x` cleanly, eases smoothly in (`1.0 → 1.15–1.18`) ahead of the focal readout, holds briefly (`holdUntilSec`), and eases smoothly back out to `1.0` (`returnOffsetSec`) — never jumping straight into a zoomed state or zooming every clip consecutively.
   - Injects **varied native CapCut SFX beats** from `./sfx_catalog.json` (real local `CapCut\User Data\Cache\music\*.mp3` files grouped by `pain`, `payoff`, `wow` — rotating sounds per beat at `0.28–0.32` volume, no BGM).

## Standard End-to-End Direct-from-CapCut Workflow

When the user names a multi-timeline CapCut draft (e.g., `1211 (1)`) and asks to voice/caption its videos:
1. Run `list_drafts.ps1 -DraftName "<DraftName>"` to discover every timeline.
2. For each timeline (or raw clip / rendered export), **NEVER** edit or approve from static contact sheets (`_grid.jpg`) alone, and **NEVER** pass raw `> 8 MB` 1080p/60fps `.MOV`/`.MP4` directly to `read_file` (payload overflow risk). Always render a lightweight `<= 4 MB` 480p proxy video with burned timecode + preserved audio (`render_timeline_preview.ps1` for CapCut timelines, or `D:\Codex\tools\make_review_proxy.ps1` for raw clips/final MP4s) and **watch the proxy video directly via `read_file` (`VideoOptions`: `FPS: 2` for `<=45s` clips/full audit; for `>45s` raw clips scan in 45–60s chunks at `FPS: 1` then zoom candidate windows at `FPS: 3–4`; max 1–2 proxies per turn)** — **do NOT ask the user to manually export 480p videos**. Only use `qa_inspect.py` for 10+ clip batch inventory/loudness triage.
3. Write shot-matched scripts (respecting product specs and viral structures) and generate voiceovers via ElevenLabs (`eleven_v4`).
4. Pack all finished timelines into **ONE new multi-timeline 1080p CapCut draft** with:
   - Unique `Resources/vo_tlXX.m4a` voiceover tracks (`-16 LUFS`), preserved original video audio & stickers/text, lowered original SFX (`0.28`), and zero-space NTFS hard-linked root reverse caches;
   - **TWO independent native editable subtitle tracks** per timeline (`-SrtPath` English white top + `-ZhSrtPath` Chinese yellow bottom) so the user can review bilingual meaning directly in CapCut and 1-click delete the Chinese track before exporting;
   - Matching `dc.id == tlId == project.json` (plus `.bak` and `template-2.tmp` + `draft.extra` / `attachment_editing.json`).
5. **Do NOT burn separate bilingual preview MP4s** unless the user explicitly asks for standalone MP4 files.

## Safety & User Preference Rules

1. **Dual-Track Bilingual Subtitles Inside CapCut Draft (Default Delivery)**: Always inject BOTH an English subtitle track (white bold, upper `y=-0.56`) AND an independent Chinese subtitle track (yellow bold, lower `y=-0.73`) directly into CapCut drafts so the user can audit in CapCut and delete the entire Chinese track in 1 click. Do NOT waste time/space burning separate 480p bilingual preview MP4s unless explicitly requested.
2. **Multi-Timeline Batch Organization**: When creating CapCut drafts for a batch of multiple videos (2+), pack all videos into **ONE single multi-timeline CapCut draft** (mirroring `今日剪辑成品14条草稿`'s `Timelines\project.json` structure with named timelines like `01_...`, `02_...`, unique `Resources/okge_01.m4a` audio files, and zero-space NTFS hard-linked reverse caches) instead of cluttering the CapCut home screen with many separate drafts.
3. **Never modify an open draft in-place** (CapCut auto-saves and locks active drafts via `.locked`). Always create a new cloned draft with a descriptive name.
2. **Always keep original media paths intact** — do not duplicate gigabytes of raw `.MOV`/`.mp4` footage; reference existing source video files directly while copying small generated voiceover audio into the new draft's `Resources/` directory.
3. **CapCut refresh note**: If CapCut Desktop is already open on the Home screen when a new draft is registered in `root_meta_info.json`, tell the user to restart CapCut (or close and reopen the app) so CapCut reloads `root_meta_info.json` and displays the new draft at the top of the project list.
