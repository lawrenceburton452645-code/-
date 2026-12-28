# TikTok + CapCut 自动化剪辑工具（macOS Python 版）

将 Windows PowerShell 版的 9 个脚本移植为 Python 3，仅依赖 Python 3.9+ 标准库和 ffmpeg/ffprobe。支持 macOS CapCut 桌面版，也可处理剪映专业版的明文草稿。

## 安装

1. 将整个目录复制到 Mac，例如 `~/tiktok-capcut-mac»。下面的命令在工具目录中运行：
   ```bash
   cd ~/tiktok-capcut-mac
   ```
2. 检查 Python：`python3 --version»。macOS 自带的 Python 3.9 即可运行。
3. 建议安装完整版 ffmpeg：
   ```bash
   brew install ffmpeg
   ```
   工具会依次查找 `PATH»、`/opt/homebrew/bin»、`/usr/local/bin»，以及 CapCut、剪映应用内自带的 ffmpeg。剪映专业版的应用包可能名为 `/Applications/VideoFusion-macOS.app»。
4. 打开一次 CapCut，创建一个包含视频的草稿并保存，然后退出 CapCut。
5. 检查环境：
   ```bash
   python3 scripts/common.py
   ```

ElevenLabs 配音是可选步骤。需要配音时，在自己的 ElevenLabs 连接中配置 API 密钥；不要把密钥写入本目录或公开仓库。

## 草稿目录与文件格式

自动检测顺序：

1. `--drafts-root» 指定的目录
2. 环境变量 `CAPCUT_DRAFT_ROOT»
3. `~/Movies/CapCut/User Data/Projects/com.lveditor.draft»
4. `~/Movies/JianyingPro/User Data/Projects/com.lveditor.draft»
5. Mac App Store 版 CapCut 的沙盒目录

Windows 版通常使用 `draft_content.json»，macOS 版通常使用 `draft_info.json»。本工具会识别两种文件，并保留源草稿的格式。

**加密草稿无法编辑。** 部分剪映专业版会将草稿保存为非明文格式。工具遇到这种情况会明确报错，不会修改原草稿，也不会尝试解密。此时请使用保存明文草稿的 CapCut 国际版。

字体优先使用 CapCut/剪映自带字体，其次使用 macOS 的 PingFang SC、Arial、Helvetica、Hiragino Sans GB 等。可用环境变量 `CAPCUT_FONT_EN»、`CAPCUT_FONT_ZH»、`CAPCUT_FONT_MONO» 指定字体文件。

## 使用方法

所有脚本都支持 `--help»。参数使用 `--draft-name» 这种形式，也兼容原脚本的 `-DraftName» 写法。路径含空格时请加引号。

### 1. 查看草稿和时间线

```bash
python3 scripts/list_drafts.py
python3 scripts/list_drafts.py --draft-name "我的草稿"
```

### 2. 生成审片代理视频

```bash
# 从时间线直接渲染；只包含视频本身的原声
python3 scripts/render_timeline_preview.py --draft-name "我的草稿" \
  --timeline-name "时间线01" --output-path ~/Movies/review/preview.mp4

# 从原始素材或最终导出成片生成
python3 tools/make_review_proxy.py --input-path ~/Movies/input.mov \
  --output-path ~/Movies/review/proxy.mp4

# 截取片段；时间码显示的是原片时间
python3 tools/make_review_proxy.py --input-path ~/Movies/input.mov \
  --output-path ~/Movies/review/part.mp4 --start-sec 12 --duration-sec 8
```

时长不超过 60 秒时，时间码每 0.1 秒更新；超过 60 秒时每 0.2 秒更新。输出控制在 4 MB 以内。很长的视频会明显降低画质，建议分段审片。

### 3. 克隆单条时间线并添加配音、字幕和标题

```bash
python3 scripts/create_draft_from_timeline.py \
  --source-draft "我的草稿" --timeline-name "时间线01" \
  --new-draft-name "我的草稿 - 配音版" \
  --audio-path ~/Movies/voice.mp3 \
  --srt-path ~/Movies/en.srt --zh-srt-path ~/Movies/zh.srt \
  --title-text "Your everyday leggings just got better" \
  --style-theme classic_dark \
  --preserve-existing-audio-tracks --normalize-audio
```

- 英文和中文字幕是两条独立轨道。双语时英文位于 `y=-0.56»，中文位于 `y=-0.73»；只有英文时位于 `y=-0.60»。
- 钩子标题默认显示 0–3.5 秒，位于上方安全区 `y=+0.58»，较长标题自动分成两行。
- 配色可选：`classic_dark»、`vivid_yellow»、`clean_white»、`electric_blue»、`alert_red»。
- 提供英文字幕时，会移除克隆草稿中原有的文字轨道，与原脚本一致。
- 配音、字幕和标题都可以省略。

### 4. 批量打包多条时间线

创建 `~/Movies/manifest.json»：

```json
[
  {
    "tag": "tl01",
    "srcTl": "时间线01",
    "newTl": "01_第一条",
    "audioPath": "/Users/你的用户名/Movies/voice01.m4a",
    "enSrtPath": "/Users/你的用户名/Movies/01_en.srt",
    "zhSrtPath": "/Users/你的用户名/Movies/01_zh.srt",
    "titleText": "Watch this everyday movement",
    "titleDurationSec": 3.5,
    "styleTheme": "vivid_yellow"
  },
  {
    "tag": "tl02",
    "srcTl": "时间线02",
    "newTl": "02_第二条"
  }
]
```

```bash
python3 scripts/pack_master_draft.py --source-draft "我的草稿" \
  --master-draft-name "我的草稿 - 合集" \
  --manifest-json-path ~/Movies/manifest.json --normalize-audio
```

默认保留视频原声，原有音效音量降为 0.28。可用 `--mute-video-clips» 静音视频，用 `--sfx-volume» 调整音效。配音可省略。

### 5. 扫描音效并应用变速、缩放和音效

```bash
python3 scripts/scan_sfx_catalog.py
# 同时扫描应用缓存中的短音频
python3 scripts/scan_sfx_catalog.py --include-cache
```

音效目录 `sfx_catalog.json» 初始为空，分为 `pain»（痛点）、`payoff»（效果）、`wow»（亮点）。扫描后会写入本机音频路径，请不要把扫描后的个人目录上传到公开仓库。

创建 `~/Movies/edit_plan.json»：

```json
[
  {
    "timelineName": "01_第一条",
    "cuts": [
      {
        "start": 0.2,
        "end": 3.2,
        "speed": 1.0,
        "zoom": {
          "from": 1.0,
          "to": 1.16,
          "startOffsetSec": 0.2,
          "endOffsetSec": 1.1,
          "holdUntilSec": 1.8,
          "returnOffsetSec": 2.7
        }
      },
      {"start": 4.0, "end": 7.0, "speed": 1.5}
    ],
    "sfx": [
      {"timeSec": 0.8, "category": "wow", "volume": 0.30},
      {"timeSec": 3.2, "category": "payoff"}
    ]
  }
]
```

```bash
python3 scripts/apply_pro_edits.py --draft-name "我的草稿 - 合集" \
  --edit-plan-json-path ~/Movies/edit_plan.json \
  --new-draft-name "我的草稿 - 精剪版" --dedupe-cuts
```

- `cuts» 的起止时间对应主视频轨道第一个片段所用的源素材；未列出的重复片段会被去掉。
- 缩放关键帧的时间相对于该剪辑片段，音效时间相对于剪辑后的整条时间线。
- 建议先完成剪辑和变速，再添加配音和字幕，避免音画不同步。
- 原脚本虽然将缩放称为贝塞尔缩放，但实际写入的 `curveType» 是 `Line»，并保留左右控制点。本版保留了这一实际数据结构。
- 不加 `--new-draft-name» 会直接修改指定草稿。只对新建的副本这样做，并先关闭 CapCut。

### 6. 合成音频或烧录字幕

```bash
# 不重新编码视频，替换音频并归一化到 -16 LUFS
python3 scripts/mux_video.py --video-path ~/Movies/input.mp4 \
  --audio-path ~/Movies/voice.mp3 --output-path ~/Movies/output.mp4

# 仅在明确需要硬字幕时使用
python3 scripts/burn_bilingual_subtitles.py --video-path ~/Movies/output.mp4 \
  --bilingual-srt-path ~/Movies/bilingual.srt --output-path ~/Movies/output_subtitled.mp4
```

双语 SRT 示例：

```srt
1
00:00:00,000 --> 00:00:02,000
Look at this smooth fit.
看看这流畅的版型。
```

## 注意事项

- 创建和打包脚本不会覆盖已存在的同名草稿。原 Windows 脚本会删除同名目标草稿，这是本版有意调整的安全行为。
- 完成后重启 CapCut，使首页加载新草稿。
- 时间线预览不会混入独立配音、音乐和音效，也不会渲染字幕和缩放效果。最终审片请从 CapCut 导出成片，再用 `make_review_proxy.py» 检查。
- 审片代理中的时间码只供内部检查。默认交付的原始 AI 视频不加字幕、贴纸、标题或水印；只有用户明确要求 CapCut 后期编辑时才添加相应轨道。
- 本工具需要一个已有草稿作为模板，不能从零创建 CapCut 草稿。
