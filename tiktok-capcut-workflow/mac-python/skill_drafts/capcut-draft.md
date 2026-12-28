---
name: capcut-draft
description: 在 macOS 上查看、克隆、批量打包 CapCut 多时间线草稿，添加配音、双语字幕、标题、变速、缩放和音效，或生成审片视频时使用。
---

# macOS CapCut 多时间线草稿自动化

## 环境

- 工具目录：`/workspace/tiktok-capcut-mac/»，脚本在 `/workspace/tiktok-capcut-mac/scripts/»，审片工具为 `/workspace/tiktok-capcut-mac/tools/make_review_proxy.py»。
- CapCut 草稿位于用户的 Mac。操作草稿时在该 Mac 上运行工具；若工具尚未复制到 Mac，先将整个目录复制过去，再使用 Mac 上的实际路径。云端电脑只处理已传入的视频文件。
- 默认草稿目录：`~/Movies/CapCut/User Data/Projects/com.lveditor.draft»；不存在时回退到剪映专业版 `~/Movies/JianyingPro/User Data/Projects/com.lveditor.draft»。可用 `--drafts-root» 或环境变量 `CAPCUT_DRAFT_ROOT» 覆盖。
- macOS 草稿通常为 `draft_info.json»，Windows 草稿通常为 `draft_content.json»，工具自动识别。若草稿已加密，停止并告知用户，不尝试解密，也不修改原文件。
- 运行 `python3 /workspace/tiktok-capcut-mac/scripts/common.py» 检查环境。需要 Python 3.9+ 和 ffmpeg/ffprobe；缺少时可安装 Homebrew 版：`brew install ffmpeg»。
- 下文以 `$KIT» 代表实际工具目录，执行前替换为真实路径。

## 交付规则

- 默认交付的原始 AI 视频不加字幕、贴纸、表情、屏幕文字或水印。只有用户明确要求 CapCut 后期编辑时，才添加字幕、标题或音效轨道。
- 审片代理视频带时间码，只用于内部检查。
- 向不熟悉英语的用户提供英文内容时，附上中文翻译。
- 用户保存成品视频的日期文件夹只放视频，不放字幕或其他附属文件。
- 发布 AI 视频时提醒开启 AI 生成内容标签。

## 工作流程

1. **查看草稿**
   ```bash
   python3 "$KIT/scripts/list_drafts.py"
   python3 "$KIT/scripts/list_drafts.py" --draft-name "草稿名"
   ```

2. **动态选镜**
   ```bash
   python3 "$KIT/scripts/render_timeline_preview.py" --draft-name "草稿名" \
     --timeline-name "时间线01" --output-path "$HOME/Movies/review/preview.mp4"
   python3 "$KIT/tools/make_review_proxy.py" --input-path "$HOME/Movies/input.mov" \
     --output-path "$HOME/Movies/review/proxy.mp4" --start-sec 0 --duration-sec 10
   ```
   不超过 60 秒的视频时间码每 0.1 秒更新，超过 60 秒每 0.2 秒更新。不要只看静态拼图决定剪辑点。时间线预览不含独立配音、音乐、音效、字幕或缩放效果。

3. **创建单条新草稿**
   ```bash
   python3 "$KIT/scripts/create_draft_from_timeline.py" \
     --source-draft "草稿名" --timeline-name "时间线01" --new-draft-name "草稿名 - 新版" \
     --audio-path "$HOME/Movies/voice.m4a" \
     --srt-path "$HOME/Movies/en.srt" --zh-srt-path "$HOME/Movies/zh.srt" \
     --title-text "English hook title" --style-theme classic_dark \
     --preserve-existing-audio-tracks --normalize-audio
   ```
   省略不需要的配音、字幕或标题参数。注意：提供英文字幕会移除新草稿中原有的文字轨道。

4. **批量打包**
   两条及以上视频打包成一个多时间线草稿。清单是 JSON 数组：
   ```json
   [
     {
       "tag": "tl01",
       "srcTl": "时间线01",
       "newTl": "01_版本一",
       "audioPath": "/absolute/path/voice01.m4a",
       "enSrtPath": "/absolute/path/01_en.srt",
       "zhSrtPath": "/absolute/path/01_zh.srt",
       "titleText": "English hook title",
       "titleDurationSec": 3.5,
       "styleTheme": "classic_dark"
     }
   ]
   ```
   ```bash
   python3 "$KIT/scripts/pack_master_draft.py" --source-draft "草稿名" \
     --master-draft-name "草稿名 - 合集" --manifest-json-path "$HOME/Movies/manifest.json" \
     --normalize-audio
   ```
   配音可省略。默认保留视频原声，原有音效降为 0.28。英文轨位于 `y=-0.56»，独立中文轨位于 `y=-0.73»，标题默认显示 0–3.5 秒、位于 `y=+0.58»。
   配色在 `classic_dark»、`vivid_yellow»、`clean_white»、`electric_blue»、`alert_red» 之间轮换。

5. **变速、缩放与音效**
   ```bash
   python3 "$KIT/scripts/scan_sfx_catalog.py"
   python3 "$KIT/scripts/apply_pro_edits.py" --draft-name "新草稿" \
     --edit-plan-json-path "$HOME/Movies/edit_plan.json" --new-draft-name "新草稿 - 精剪" \
     --dedupe-cuts
   ```
   剪辑计划格式见 `$KIT/README.md» 或 `--help»。剪切时间基于主视频轨道第一个片段的源素材。只保留需要的片段以删除重复内容；慢动作过程用 1.4–1.6 倍速，重点和结尾用 1.0 倍速。
   约 35 秒视频只对 2–3 个重点缩放，从 1.0 到 1.15–1.18，停留后回到 1.0。音效按 `pain»、`payoff»、`wow» 分类轮换，音量 0.28–0.32。
   尽量先剪辑变速，再添加配音和字幕；若之后改变时长，重新核对字幕和配音同步。

6. **独立视频处理**
   - `scripts/mux_video.py --video-path ... --audio-path ... --output-path ...»：复制视频流并替换为 −16 LUFS 音频。
   - `scripts/burn_bilingual_subtitles.py --video-path ... --bilingual-srt-path ... --output-path ...»：只在用户明确要求硬字幕时使用。双语 SRT 每条第一行英文、第二行中文。

## 安全与验收

- 不修改用户正在打开的草稿。始终创建新草稿；使用 `apply_pro_edits.py» 时优先加 `--new-draft-name»。
- 保留原始视频路径，不复制大量原始素材。配音复制到新草稿的 `Resources/»。
- 检查每条时间线的 ID 一致、素材存在。完成后提醒用户重启 CapCut。
- 导出成片前，提醒用户删除中文审阅字幕轨道（如用户不希望发布中文字幕）。
- 用户要求后期成片审检时，导出后生成代理视频，完整检查画面和声音。
- 同步到公开仓库前，移除密钥、个人路径和扫描生成的本机音效目录。
