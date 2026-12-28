# TikTok 自动化剪辑与动态审片全流程套件（脱敏便携版）

本压缩包整合了完整的 **TikTok UGC 脚本写作 → ElevenLabs 配音 → 轻量带时间码动态看片选镜 → CapCut 多时间线打包（变速/呼吸感关键帧/双轨中英字幕/钩子标题/本地音效） → 端到端动态审片质检** 全流程。

> **安全说明**：本包已进行全量密钥扫描，**不含任何 API Key、Token、私钥或账号凭证**，可放心分发或迁移到新电脑。

---

## 目录结构

- `skills/tiktok-voiceover-sop/SKILL.md`
  - US TikTok Shop UGC 文案方法论（低/中/高客单、9 大心理结构 × 3 大转化骨架、标题/CTA）
  - ElevenLabs 音色语速校准参数表（仅包含公开音色 ID，无 API Key）
  - 动态看片审片 + 交付前 3 项质检门禁 SOP
- `skills/capcut-draft/`
  - `SKILL.md`：CapCut 桌面版多时间线草稿自动化工作流说明
  - `sfx_catalog.json`：本地音效索引模板（新电脑可运行 `scan_sfx_catalog.ps1` 自动重建）
  - `scripts/`：8 个全套 PowerShell 自动化脚本：
    1. `list_drafts.ps1` — 扫描草稿与多时间线结构
    2. `render_timeline_preview.ps1` — 渲染带自适应时间码（`<=60s` 0.1s / `>60s` 0.2s）与原声的 480p 预览
    3. `create_draft_from_timeline.ps1` — 克隆时间线并注入配音、双轨中英字幕、0–3.5s 钩子标题
    4. `pack_master_draft.ps1` — 批量打包多时间线到 1 个 CapCut 主草稿
    5. `apply_pro_edits.ps1` — 自动去重变速 + 贝塞尔呼吸感关键帧缩放 + 轮换本地 SFX
    6. `burn_bilingual_subtitles.ps1` — 独立 MP4 硬烧双语字幕（按需）
    7. `mux_video.ps1` — 无损音视频合成与响度归一化
    8. `scan_sfx_catalog.ps1` — 扫描本机 CapCut 缓存音效目录
- `tools/make_review_proxy.ps1`
  - 任意 `.MOV` / `.MP4` 原片或导出成片一键压成 `<= 4 MB` 480p 代理视频（带自适应 `0.1s / 0.2s` 时间码水印 + 保留音轨，支持 `-StartSec` / `-DurationSec` 切片）

---

## 新电脑部署步骤（3 步即可跑通）

### 第 1 步：放入 Skills 与工具脚本
1. 将 `skills/capcut-draft` 和 `skills/tiktok-voiceover-sop` 两个文件夹复制到目标电脑的 skills 目录（例如：`C:\Users\<用户名>\.gemini\config\skills\`）。
2. 将 `tools/make_review_proxy.ps1` 放到 `D:\Codex\tools\make_review_proxy.ps1`（如果新电脑使用其他工作目录，把 `SKILL.md` 里的路径同步改一下即可）。

### 第 2 步：准备本地依赖（无需手动配置密钥到本包）
1. **CapCut 桌面版**：安装即可，所有脚本会自动调用 CapCut 自带的 `ffmpeg.exe` 与字体，零额外依赖。
2. **ElevenLabs MCP**：在新电脑的 MCP 配置中自行启用 ElevenLabs MCP 并填入你自己的 ElevenLabs API Key（注意：如使用个人克隆音色，请确保该 Key 对应同一 ElevenLabs 账号，或在 `tiktok-voiceover-sop/SKILL.md` 中替换为你账号下的 `voice_id`）。
3. **CapCut MCP（可选）**：如需通过 MCP 辅助操作草稿，在新电脑上自行启用本地 `capcut` MCP 即可。

### 第 3 步：添加全局审片铁律（推荐）
将下面这段话粘贴到新电脑的全局规则文件（如 `AGENTS.md` / `codex.md`），确保哪怕不触发特定 Skill 的纯 ffmpeg 剪辑也强制动态看片：

> **视频剪辑与审片铁律**：涉及任何视频素材选镜、卡切点或成片质检（无论是否使用 CapCut/TikTok），**严禁只看静态抽帧拼图（如 12/20 宫格 `_grid.jpg`）就决定切点或过审**。严禁直接对 `> 8 MB` 原片调用 `read_file`；统一先用 `make_review_proxy.ps1`（或 `render_timeline_preview.ps1`）生成带时间码水印与音轨的 `<= 4 MB` 480p 轻量代理视频，再通过 `read_file` 直接看视频动态（每轮最多 1–2 条；>45s 长素材先 `FPS: 1` 分段定位，再对关键动作段用 `FPS: 3~4` 精看卡点；成片交付前必须从头到尾带音轨动态看完 `FPS: 2+` 确认无空转、无半截动作、无串音且画音对齐）。
