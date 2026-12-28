---
name: tiktok-voiceover-sop
description: >-
  End-to-end US TikTok Shop UGC conversion scriptwriting, ElevenLabs voiceover (爆款音色1/2/3 & ok哥 with
  pre-calibrated English speaking speeds), and CapCut multi-timeline production SOP (with dual-track EN+ZH
  native subtitles + 0-3.5s upper safe-zone Hook Title track). Load this skill whenever the user asks to
  script, voice, or batch-produce TikTok Shop videos or CapCut drafts.
---

# US TikTok Shop UGC Scriptwriting, ElevenLabs Voiceover & CapCut Production SOP

## 0. Dual-Mode Operation & Highest Priority Rules

- **Priority Order**: User's latest explicit instruction > Current task input > Built-in rules. When user requests a local edit ("只改这一句" / "其他不动"), modify ONLY that part.
- **Mode A — Existing CapCut Draft / Footage Voiceover (Default High-Frequency Mode)**:
  - Apply the full UGC copywriting engine below to write shot-synced English voiceovers matching each timeline's exact shots & duration.
  - Inject into ONE new multi-timeline CapCut draft: `-16 LUFS` voiceover (`100%`) + preserved original video sound + lowered SFX (`28%`) + **dual independent EN/ZH subtitle tracks** + **0–3.5s upper safe-zone Hook Title track**.
  - Deliver a concise summary table including **1 Scroll-Stopping English Title (≤45 chars, typed)** + **1 Caption** per timeline. Do NOT bloat output with full 6-part pre-production reports.
- **Mode B — Pre-Production Scripting from Scratch** (triggered when user asks to plan/write new scripts from scratch):
  - Output: (1) Consumer & Product Diagnosis, (2) 3 Truly Distinct Directions (A/B/C differing in ≥2 dimensions: angle, psych structure, conversion skeleton, CTA), (3) Per-option Title (≤45 chars) + Shop Title (≤30 chars) + Caption + Shot-by-Shot Storyboard + Exact Voiceover, (4) Comparison -> lock user's pick for single-version refinement.

---

## 1. US TikTok Shop UGC Copywriting Engine (Core Methodology)

### A. Fact Isolation & Strong Expression ≠ Fabricating Facts
- **NEVER fabricate objective facts**: no invented features, mixing product models, fake prices, fake discounts, fake Free Shipping, fake Low Stock (`Only 3 left`), fake price-increase deadlines, fake sales/reviews, or unconfirmed `I've used this for months` claims.
- **DO use bold, scroll-stopping subjective expression**: strong opinions, contrast, curiosity, TikTok-native punchy American English short/fragment sentences (*"This is actually crazy."*, *"I'm done doing it the old way."*, *"Why is nobody talking about this?"*, *"Watch this."*, *"No squinting."*, *"That's the whole point."*). Never water strong copy down into bland *"useful / convenient / pretty good"*.

### B. All 3 Price-Tier Persuasion Engines (User-Defined, Never Guessed!)
- **Rule**: Never guess low/mid/high tier from a dollar number alone. For a new product without a confirmed tier, ask once: *"按低客单、中客单还是高客单逻辑来做？当前有什么真实促销？"* (or rotate tiers when the user wants diverse test structures).
  - **Low-Ticket (低客单｜快速成交 — *"Why should I try this right now?"*)**: Strong Hook → Fast product reveal → Core visual result → 1 strongest buy reason → 1–2 supporting points → Real promo (if any) → Strong direct CTA. Fast, low friction, minimal explanation.
  - **Mid-Ticket (中客单｜证明值得 — *"Why is this worth the price?"*)**: Specific pain/need → Core result proof → Why the result matters → 1–2 same-direction values → Real scene → Address 1 main objection → Value anchor → CTA. Promo lowers barrier, never replaces value.
  - **High-Ticket (高客单｜建立决策合理性 — *"Why change what already works & pay more?"*)**: Real need → Old method works, BUT hidden endurance cost → What changes → Multiple real visual proofs (more evidence, not more adjectives) → Address 1–3 key objections → Long-term value → Value anchor → CTA.

### C. Consumer-First Copy (Anti-Spec-Sheet Rules)
- Start from **lived annoyance & old-method endurance cost**, not feature lists. Break pain down to exact physical actions (e.g., bending blades in corners, stepping on floppy tape, squinting at tiny marks).
- **6 Convenience Forms** (always check, write as behavior change, not *"it's convenient"*): (1) Fewer steps, (2) Fewer devices, (3) Fewer interruptions, (4) Two things at once, (5) Automatic action, (6) Less mental effort/checking. Also check non-convenience values (Safety, Accuracy, Durability, Peace of Mind, Gift/Emotional value).
- **Ban spec-sheet chaining**: avoid consecutive *"It has... It also has... Plus... On top of that..."*. Use **scene flow**, keep all supporting points reinforcing **one core purchase reason**, and close body with a **Final Value Anchor** (*"All of that means..."*).
- **VO / Text / Visual Division**: Visual proves it; Text shows keywords/numbers/title; Voiceover explains *why it matters to the viewer*.

### D. 9 Psychological Structures × 3 Conversion Skeletons (Rotate to Prevent Repetition)
- **9 Psychological Structures**:
  `A` Old-Method Replacement | `B` Specific Pain Solver | `C` Continuous Scene Flow | `D` Convenience/Fewer-Steps | `E` Behavior Change | `F` Result-First Curiosity | `G` Relatable Problem | `H` Real Reason to Buy (Reframe) | `I` Old Path vs New Path.
- **3 Conversion Skeletons**:
  - **Skeleton A (Direct Sales Push)**: Strong Hook → Fast product clarity → Core result → 1–2 aligned values → Everyday reason → Value anchor → CTA.
  - **Skeleton B (Proof-First Demo)**: Question/Doubt Hook → Immediate visual demo → Real result → *"So what?"* viewer meaning → Value anchor → CTA.
  - **Skeleton C (All-Day / Everyday Routine)**: Daily friction → Core experience → Natural secondary moments → Why you'll keep using it → Life value → CTA.
- **Proven Batch Archetypes (from user's verified winners)**:
  1. *Deserves a Raise + Return Reversal* (`H + A`) — only use sale-regret twist when a real sale/promo is confirmed!
  2. *Gift / Heavy-Duty Practical Reversal* (`A/I + B`) — contrast safety/durability/accuracy vs old method.
  3. *Everyday Repeat-Buyer / Routine Recommendation* (`C/E + C`) — natural owner-style recommendation.

### E. Scroll-Stopping Titles, Captions & 8-Type CTA + Outro B-Roll Rule
- **Video Title (≤45 chars, NEVER a dry summary)**: Choose **Type A (Controversy / Contrast)** (*"Stop Bending Your Tape Measure"*, *"I'd Ditch Regular Tapes For This"*) or **Type B (Clear Benefit)** (*"Read Inside Corners With Zero Bending"*). Title stops the scroll; Hook keeps them watching (don't repeat verbatim).
  - **In-CapCut Title Track**: Inject automatically on an independent text track at **`0–3.5s`**, upper safe zone **`y = +0.58`**, bold white on dark pill (`TitleText` in `pack_master_draft.ps1`).
- **TikTok Shop Title (Mode B, ≤30 chars)**: Product category + 1 key feature (never a CTA).
- **Caption**: 1–2 punchy lines adding context/comment energy (don't copy VO).
- **8 CTA Structures (1–3 sentences, match persona & facts)**:
  - *No promo required*: `A` Value Confirmation (*"Honestly worth having—linked below"*) | `B` Natural Link (*"If you want this exact one, linked below"*) | `H` Review Wrap-up.
  - *Only when user confirms real promo/price/stock*: `C` Real Deal/Free Shipping | `D` Price Going Back Up | `E` Real Price Anchor (*"less than two coffees"*) | `F` Real Low Stock | `G` Real Flash Sale.
- **Outro / B-Roll Conversion Fill (Last ~4–8s)**: Never leave product-shot/thumbs-up endings silent or flat. Fill tightly with **post-use satisfaction feeling + high-converting CTA** (rotating across: *"once you use this you can't go back"*, *"pays for itself on project one"*, *"upgrade your own toolbox or gift someone who'll use it weekly"*).

---

## 2. Pre-Calibrated ElevenLabs Voices (No Re-Testing Needed)

- **Model**: Local `elevenlabs` MCP `text_to_speech` supports `eleven_v3`, `eleven_multilingual_v2`, `eleven_flash_v2_5` (use `eleven_v3` or `eleven_multilingual_v2` on this PC; when `eleven_v4` studio flow is available, use `flow_id: 4oJDueWEtbTgcOnr35aH` with `generations_count: 2`).

| Voice Name | `voice_id` | Characteristics | Speed (`eleven_v4`) | s/word | Best Fit |
| :--- | :--- | :--- | :---: | :---: | :--- |
| **爆款音色1** | `5rnoMOdgrzFrdvdMbB0U` | Young male, US Southern | **3.16 w/s** (190 WPM) | `0.316s` | Fast punchy hooks, short-medium reversals |
| **爆款音色2** | `tPUfd2O20igSeR9Wh3O4` | Young male, US Standard | **3.04 w/s** (182 WPM) | `0.330s` | Steady storytelling, detailed demos, long clips |
| **爆款音色3** | `rzN7dtG9SGYJQyr1JH6X` | Young male, US Standard | **3.08 w/s** (185 WPM) | `0.325s` | Balanced comparisons, durability & feature demos |
| **ok哥** | `nA89je0ITXO22VKclqhy` | Cloned male | **3.20 w/s** (192 WPM) | `0.312s` | Energetic general-purpose |

---

## 3. Built-In Product Fact Sheet

- **LOZLIN LM-5019 Top-Window Auto-Lock Tape Measure (`5m / 16ft`, `19mm`)**:
  - **TRUE**: Built-in **clear top viewing window** with bold magnified direct reading (zero bending/squinting); **auto-lock on pull** + **blue push-button smooth retract** (no snapback); **rugged, drop-resistant flat-back housing** (butts flush against walls); **sturdy low-glare matte dual-scale blade** (inch + cm).
  - **FALSE (NEVER claim)**: digital LCD screen, auto-saving 20 measurements, magnetic hook, laser distance.
- **Any New Product**: Confirm real specs, model boundaries, price tier, and real promo conditions BEFORE writing scripts or spending ElevenLabs credits.

---

## 4. Default Audio Mix, Subtitles & Anti-Lag CapCut Execution SOP

1. **Inspect Draft First**: Run `list_drafts.ps1 -DraftName "<Draft>"`. Ask any unclear scope/product/promo questions via `ask_question` before spending credits.
2. **Direct Dynamic Video Inspection via Lightweight Proxy (HARD GUARDRAIL — NEVER Edit or Approve from Static Contact Sheets Alone)**:
   - **NEVER rely on static contact sheets (`_grid.jpg`, 12/20-panel grids) to pick cuts or approve edits**: static grids hide continuous motion failures (light touch vs. real shake, drill spinning idle vs. driving flush, half-finished pry/install cuts, fumbled retries, and VO/visual desync).
   - **Proxy First with Burned Timecode + Audio (Anti-Crash & Precision)**: **NEVER** call `read_file` directly on raw 1080p/60fps `.MOV`/`.MP4` files `> 8 MB` (which overflows multimodal payload limits and triggers `This error is likely temporary`). Instead, always transcode raw clips or rendered exports into a lightweight **480p proxy MP4 (`<= 4 MB`, 750k video + 64k audio + top-left `MM:SS.s` timecode watermark)** in `D:\Codex\...`:
     - CapCut timeline (raw/rough-cut visual + embedded video audio only; does **not** mix separate VO/BGM/SFX tracks): `powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\杨\.gemini\config\skills\capcut-draft\scripts\render_timeline_preview.ps1" -DraftName "<Draft>" -TimelineName "<TL>" -OutputPath "D:\Codex\...\preview.mp4"`
     - Standalone raw clip or final exported MP4 (for full mixed VO+SFX+subtitle QA): `powershell -NoProfile -ExecutionPolicy Bypass -File "D:\Codex\tools\make_review_proxy.ps1" -InputPath "<in.mp4>" -OutputPath "D:\Codex\...\proxy.mp4"` (auto `0.1s` timecode for `<=60s`, `0.2s` for `>60s`; supports `-StartSec` / `-DurationSec`).
   - **Watch the Proxy Video Directly via `read_file` (`VideoOptions`)** (max **1–2** proxy videos per turn):
     - **Short/Medium Clips (`<= 45s`)**: Watch proxy directly with `FPS: 2`, `MediaResolution: low` or `medium`, reading exact timestamps from the burned timecode badge (lock strongest shake, cleanest pry/install, zero idle spinning or fumbles).
     - **Long Raw Footage (`> 45s`) — Two-Stage Scan**: First scan in `45–60s` chunks at `FPS: 1` to locate candidate moments, then inspect only the candidate `5–15s` windows at `FPS: 3–4`, `MediaResolution: medium` for precision cut-points (prevents context bloat & attention drift).
     - **Demoted `qa_inspect.py`**: Only use `python D:\Codex\tools\qa_inspect.py` for high-volume (10+ clips) inventory triage or ffprobe/loudness stats — **NEVER** as the sole basis for cut selection or final QA.
   - **HARD PRE-EXPORT & POST-RENDER QA GATE (NEVER SKIP BEFORE DELIVERY OR PUBLISH)**:
     1. **Language Consistency Check**: Programmatically scan generated `.ass`/`.srt` before encoding and abort if a non-English (e.g., Spanish) video contains leftover English hook/template phrases (`BE HONEST`, `EYEBALLED`, `STOP USING`, `LINKED BELOW`, etc.).
     2. **AI Watermark Crop Check**: Any AI clip MUST be cropped `>=5%` to remove corner AI badges (prefer 100% real footage whenever available).
     3. **Mandatory End-to-End Dynamic Video Audit**: Print `[Seg Window | Clip | Spoken VO]` before render, then after render convert the final export to a `<= 4 MB` 480p proxy (preserving final audio) and **watch the full video + listen to audio directly via `read_file` (`ContentLayers: ["frames", "audio"]`, `FPS: 2+`)** to verify every cut has clean, complete motion, zero idle/fumbled actions, zero raw-clip speech bleed, and exact VO/visual sync before showing or delivering the export.
3. **Generate & Calibrate Audio**: Target words `≈ (video_dur - 1.2) * voice_wps`. Normalize to `-16 LUFS` stereo `.m4a` (`48 kHz`, `192k`). If a take slightly exceeds video length, apply gentle `atempo` (`1.03–1.16`) and scale SRT timestamps by `1 / tempo`. For >50s takes missing inline `words`, check `words_download_url` or distribute proportionally by character count.
4. **Pack ONE Verified Multi-Timeline CapCut Draft** via `C:\Users\杨\.gemini\config\skills\capcut-draft\scripts\pack_master_draft.ps1`:
   - **Audio Mix (Default)**: Voiceover `100%` + **original video sound preserved untouched (`100%`, pitch-preserved `is_tone_modify=true` on sped-up clips)** + varied local CapCut SFX beats (`sfx_catalog.json`, `28–32%` volume, NO BGM).
   - **Pro Visual Editing (Viewer-Perspective Pacing)**:
     - **De-duplication & Speed Ramping**: Cut out duplicate/fumbled takes; speed up slow process actions (`1.4x–1.6x`) while keeping pain-point fails, key number readouts, and CTA outro at `1.0x`.
     - **Smooth Breathing-Room Keyframe Zoom (Restrained!)**: Use `apply_pro_edits.ps1` (`KFTypeScaleX/Y`, `Bezier` S-curve) selectively on **only 2–3 core selling-point / readout moments** per ~35s video (leave other shots cleanly at `1.0x` for visual breathing room). Always start cleanly at `1.0x`, ease smoothly in (`1.0 → 1.15–1.18`), hold briefly, and ease smoothly back to `1.0x` — never start a cut already zoomed in or zoom consecutive clips back-to-back.
   - **Subtitles & Title Inside CapCut (Rotatable Palettes — Never Monotonous)**:
     - Rotate `styleTheme` across `classic_dark`, `vivid_yellow`, `clean_white`, `electric_blue`, `alert_red` to match each video's visual tone so BOTH the **0–3.5s auto-wrapped 2-line Hook Title** (`y = +0.58`, `size = 9.0`) AND the **English Subtitle Track** (`y = -0.56`) vary cleanly across videos, while the **independent Chinese Review Track** (`y = -0.73`) automatically picks a non-colliding contrasting color (1-click delete before export).
   - **No redundant 480p bilingual preview MP4s** unless explicitly requested. Never overwrite an open CapCut draft. Verify every timeline reports `id_match=True` and `exists=True`.
5. **Deliver**: Concise table with Timeline, Duration, Structure/Tier, Voice, **Video Title (≤45 chars + type)**, and **Caption**, plus reminder to restart CapCut.

## 5. Completed Production Ledger

- **`1207.mov`** (`33.90s`, standalone 1080p): `爆款音色3` (`Desktop\1080p\1207_爆款音色3_英文配音_1080p无字幕成片.mp4`).
- **`1208`** (8 timelines): CapCut draft `1208 - 3爆款音色英文配音合集`.
- **`1211 (1)`** (11 timelines): Dual-track EN+ZH CapCut draft `1211 (1) - 3爆款音色双轨中英字幕合集`.
- **`1214 (1)`** (4 timelines): Dual-track EN+ZH + Hook Title CapCut draft `1214 (1) - 3爆款音色双轨中英字幕合集`.
- **`1215 (1)`** (2 raw long clips → 35.6s/36.6s): Upgraded pro workflow draft `1215 (1) - 呼吸感关键帧样板` (de-duplicated + 1.5x–1.6x pitch-preserved speed ramping + restrained breathing-room keyframe zoom + rotated local CapCut SFX + rotatable Title/Subtitle color palettes).
