---
name: "colorfulkoala-grok-video"
description: "Colorfulkoala 美区 TikTok Shop 带货视频端到端快速流程：读产品库与模板库 → 9×3 脚本轮换与卖点—动作策划 → 按 colorfulkoala-grok-video-model-fit 写细致 3 镜头硬切提示词 → 默认用内置视频生成直接出片（不做交付前逐帧质检）→ 同步交付到聊天与用户 Mac 桌面/素材库/视频/<MMDD>/（仅放 .mp4）；同时覆盖同行爆款 LOCK/REPLACE 拆解与复刻。"
---
# Colorfulkoala 带货视频快速流程（读库 → 轮换策划 → 写词 → 内置直出 → Mac 归档）

本技能定义 Colorfulkoala 美区 TikTok Shop 带货视频的完整工作流。提示词细致度、禁用词、分镜节奏与 7210 版型防错红线统一以 [colorfulkoala-grok-video-model-fit](sand-workflow:colorfulkoala-grok-video-model-fit) 为准。

一条主线，四步：**① 读库锁产品 → ② 脚本轮换定创意与卖点动作 → ③ 写 3 镜头硬切细致提示词 → ④ 内置视频生成直出并归档。** 中间不停下来等提示词确认（大批量除外），不做交付前逐帧质检。

---

## 1. 适用场景

- 为 Colorfulkoala 款号（主力 7210 / 7211）制作美区 TikTok Shop 挂车或引流带货视频。
- 拆解用户提供的同行爆款、自家店铺或 Instagram 参考视频，并换品复刻。
- 用户说「直接生成」「再来两条」「做变体」「导出」。

> 挂车图文（3–5 张图）用 [tiktok-product-video] 并可参考 `guides/atelier-canvas/README.md` 的电商套图蓝图；TikTok 违规申诉见 `/workspace/video-workflow/skills/tiktok-video-appeal/`。

---

## 2. 核心用户规则与权威顺序

### 2.1 成片与流程规则

- **生成渠道**：默认使用**内置视频生成**，不接外部付费 API（除非用户明确要求）。
- **无字无水印**：成片绝对不能有字幕、贴纸、emoji、图标、屏幕文字或水印；靠提示词保证，**不做交付前逐帧/抽帧质检**。
- **直出节奏**：单条或 1–2 条写好直接生成；**大批量（多条、多色、多变体）先报方向和数量，等用户确认再跑**。
- **口播与翻译**：需要口播时用自然美式英语，结尾加橙色购物车引导（不含价格与虚假稀缺）；用户听不懂英文口播，**每次交付必附中文翻译与字幕建议（发在聊天里）**，并提醒发布时开启 **AIGC 标签**。
- **双端交付（文件夹仅放视频）**：成品同时发在聊天，并同步到用户 Mac `/Users/colorfulkoala/Desktop/素材库/视频/<MMDD>/`（北京时间日期）；**该文件夹里只放 `.mp4` 文件**，不放 `.txt` 字幕或其他附带文件。

### 2.2 权威顺序

1. 用户当次的文字要求。
2. 当前 TikTok 商品页与产品库事实（冲突时以当前页面及用户明确说明为准）。
3. [colorfulkoala-grok-video-model-fit](sand-workflow:colorfulkoala-grok-video-model-fit) 与本技能。
4. 模板库、爆款拆解结论与 `guides/atelier-canvas/README.md` 通用方法论。
5. 旧历史资料（飞书/即梦/旧规则文档）仅作参考，不得覆盖以上规则。

---

## 3. 资料库索引（按需读取，不整库加载）

| 用途 | 路径 | 读什么 |
|---|---|---|
| 产品库总表 | `/workspace/colorfulkoala/产品库/index.md` | 14 个链接排名、主力颜色、7210/7211 三个链接对比 |
| 7210/7211 主链接 | `/workspace/colorfulkoala/产品库/7210-7211_1730207819356213554/7210-7211_1730207819356213554.md` | 颜色尺码销量、结构事实、卖点、视频注意事项 |
| 7210 黑色官图 | `/workspace/colorfulkoala/产品库/7210-7211_1730207819356213554/images/black_official/` | 优先干净图 `7210_black_side_view_08.jpg` + `7210_black_back_view_06.jpg` |
| 7210 官方 Logo 图 | `7210_logo_upright_official.png`（素材目录） | 仅需后腰近景露标时作参考；`logo位置_用户标注.png` 带截图框与箭头，**严禁当参考图** |
| 脚本轮换记录 | `/workspace/video-workflow/script_rotation_log.md` | 查最近用过的 9×3 组合，防重复 |
| 模板库 | `/workspace/colorfulkoala/模板库/7210_模板ABC.md` 与 `爆款拆解_2026-12-09_新增5条.md` | 开头钩子、人群切角、不能照搬清单 |
| 同行爆款拆解 | `/workspace/同行爆款/同行爆款拆解.md`、`/workspace/爆款拆解/2026-12-09/拆解报告.md` | 行业互动规律与避坑 |
| Atelier-Canvas 方法论 | `/workspace/video-workflow/atelier_canvas_distilled.md`（GitHub `guides/atelier-canvas/README.md`） | 卖点—动作对应、五要素、`LOCK/REPLACE` 拉片、电商套图蓝图 |
| 离线开源灵感库 | `/workspace/atelier-canvas/src/features/inspiration/` | 1.7 万+ 条提示词与带货技能 JSON |
| 真实感英文短语 | `/workspace/video-workflow/guides/ai-video-realism/README.md` | 实拍场景、动作与光线短语（禁用其中脸部毛孔/斑驳词） |

---

## 4. 第一步：锁产品事实与参考图

1. 确认款号与链接（7210/7211 默认原链接 `1730207819356213554`）。
2. **7210/7211 客观产品事实**（只供内部核对，写入提示词时必须遵守 `model-fit` 的零 `seam` 词规则）：
   - 高腰宽平腰头、Dreamlux 哑光面料（81% 尼龙 + 19% 莱卡）、内袋在腰头内侧（**无外侧口袋**）、25" = 7210 / 28" = 7211、尺码 XS–XXL（不说 petite / plus size / 加绒 / 保暖 / 价格 / Back to School）。
   - 颜色优先 **Black**，其次 Dark Carbon。
   - **防错款动作**：不写掀上衣、提拉/拉开腰头、拉扯面料、手伸进口袋；用短款修身上衣自然露出高腰线，配合正常走动、转身或稳健深蹲展示贴合度。
3. **选参考图**：只挑 **1–2 张干净无标注图**（如 `7210_black_side_view_08.jpg` + `7210_black_back_view_06.jpg`），并在提示词开头明确每张图的锁定职责。

---

## 5. 第二步：脚本轮换与卖点—动作策划

1. 读取 `/workspace/video-workflow/script_rotation_log.md`，从 **9 种心理结构 × 3 种转化骨架** 中挑选近期未用过的新组合，并确定人群 × 场景 × 表达方向（可结合 Atelier-Canvas 的 A 强痛点 / B 氛围种草 / C 感官放大 / D 松弛感陪伴）。
2. 写清本条的 **「卖点｜画面兑现动作｜口播方向」** 对应关系：画面只稳稳兑现 1–2 个核心可见证明（丰满翘臀曲线、高腰不卷边、纯黑哑光腿型贴合），其余卖点交由口播补充。
3. 禁止 AI 人物说虚假个人经历（“我穿了三年”“产后”“瘦了 X 磅”）或健康/减重功效声明。

---

## 6. 第三步：写提示词（严格执行 `model-fit` 全部红线）

- **长度与语言**：英文细致自然语言，写满至 **3,400–3,850 字符**（严格低于 4096 上限）。
- **分镜与节奏**：10 秒安排 **3 个整帧硬切分镜（`Hard cut to ...`）**，每镜约 3–3.3 秒，每镜写全五要素（主体/场景道具/起止动作/单一运镜/声音），**严禁慢动作、严禁局部残影、严禁快速换腿**（正常走动、转身、稳健深蹲均可）。
- **零禁用词**：全文 0 次出现 `seam / seams / seamless / stitch / stitching / yoke / paneling / pocket`，0 次出现 `uneven / skin texture / pores / dappled / blemishes / ordinary / plain-looking`，0 次出现 `slowly / gently / smoothly / relaxed / softly / one continuous shot`。
- **固定视觉锁与收尾**：
  - 裤腿锁：`each leg is wrapped in one single unbroken tube of solid matte black knit with completely blank outer thighs and calves, zero vertical lines, zero ridges, zero dividing lines, and zero bands down the sides of the legs`
  - 人物与光影：`pretty young American fitness creator, clear healthy smooth complexion, soft even natural daylight, hourglass athletic build with a narrow waist, noticeably full wide hips, prominent round lifted glutes, and toned thighs`
  - 切镜与无字收尾：`Strictly real-time normal everyday speed, clean full-frame instant hard cuts with zero partial ghosting or semi-transparent leg overlap. Clean natural phone footage, plain frame, plain unmarked props. No on-screen text, captions, stickers, emoji or watermark.`

---

## 7. 第四步：内置生成、同步归档与记录

1. **提示词文字自检**（字符数、3 镜头硬切、参考图职责、禁用词 0 命中）通过后，**直接调用内置视频生成**（9:16 竖屏，720p，10 秒，每条只提交一次；不自动重提）。
2. **保存与同步**：
   - 本地备份提示词到 `/workspace/video-workflow/<项目日期>/`，成片先落本地再同步到用户 Mac：`/Users/colorfulkoala/Desktop/素材库/视频/<MMDD>/<清晰中文片名>.mp4`。
   - **Mac 文件夹内只放 `.mp4` 文件**，不放任何 `.txt` 或其他文件。
3. **更新轮换日志**：把日期、SKU、片名与「心理结构 × 转化骨架」追加到 `/workspace/video-workflow/script_rotation_log.md`。
4. **聊天交付内容**：
   - 直接发成片视频，说明所用「心理结构 × 转化骨架」、时长、分辨率、字符数与 Mac 归档路径。
   - 有英文口播时附**字幕建议与中文翻译**。
   - 提醒发布 TikTok 时勾选 **AIGC 标签**，并如实说明未做交付前逐帧质检。

---

## 8. 拆解同行爆款与换品复刻（按需）

1. **证据优先**：先看完整视频再按需抽帧；按真实物理镜头逐镜记录「时间段｜景别｜运镜｜主体动作｜氛围｜口播」，区分 `observed` 与 `inferred`，口播附中文翻译。
2. **四态迁移矩阵**：逐项标出 `LOCK / REPLACE / ADAPT / REMOVE`；换品时按 `产品 → 物理结构 → 穿着交互 → 动作` 重建 7210 可证实动作（绝不复制原片人物、品牌、水印、字幕、音乐，也绝不照搬慢动作或一镜到底）。
3. **过滤无效爆款**：带广告投放痕迹、超大博主个人故事、靠节点慢慢堆量的不作为主力模板；优先看自然点赞率、收藏率与后台出单。
4. 拆完直接给结论与可落地方向，要出片时回到第 5–7 步执行。

---

## 9. 安全边界

- 出镜人物明确为成年人（默认 25–28 岁），画面与口播符合平台商品演示规范。
- 不编造价格、折扣、库存与功效；不代发布视频、不提交店铺后台操作、不输出凭证。
