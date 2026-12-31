---
name: colorfulkoala-grok-video-model-fit
description: Colorfulkoala 带货视频提示词与策划总规范（适配内置视频生成与 Muse Video 2）：15 秒 4 镜整帧硬切、iPhone 30fps 实拍光学锁、中性自然光与美式生活痕迹、生活反差转化钩子、9×3 轮换+3 维度去重、可见面合同与主证明六问、7210 尺码/销量红线、零 seam 词+腿侧视觉锁与同行爆款 LOCK/REPLACE 拉片迁移。
---

# Colorfulkoala 视频提示词与策划总规范（内置视频生成 & Muse Video 2）

本技能是 [colorfulkoala-grok-video](sand-workflow:colorfulkoala-grok-video) 的统一提示词与质量执行标准，整合了 7210/7211 实测沉淀、**Atelier-Canvas（麻衣画布）** 通用方法论、AI 实拍真实感光学规范、2026 年 12 月美区 300k+ 爆款拉片规律以及 GitHub 知识库全量审计沉淀（可见面合同、主证明六问、3 维度去重与 7210 尺码/销量红线），同时适用于 **内置视频生成（默认，不接外部 API）** 与 **Meta Muse Video 2**。

---

## 0. 绝对红线（提交前逐条硬核对，任一条不达标禁止生成）

1. **严禁 AI 慢动作**：提示词必须写明 `strictly real-time everyday speed, normal everyday movement, snappy TikTok UGC editing rhythm, strictly no slow motion, no floaty movement`。彻底禁用 `slowly`、`gently`、`smooth`、`smoothly`、`relaxed`、`softly`、`gracefully`、`drifting`、`stance`（含 `distance`）、`shifts her weight`、`small nod`、`one continuous shot`。
2. **默认 15 秒 4 镜头整帧硬切（10 秒用 3 镜），严禁局部残影重叠**：
   - 默认做 **15 秒 4 个整帧硬切分镜**（`Hard cut to ...`，按动作实际时长分配，约 3.5–4 秒/镜），景别与机位角度明确变化（**不强制开场中近景**）。
   - 切镜要么**整帧硬切**，要么**整个画面统一叠化**，绝不允许腿部或局部肢体半透明残影重叠（必写 `clean full-frame instant hard cuts with zero partial ghosting, zero semi-transparent leg overlap, and zero double exposure`）。
3. **全文零 `seam` 系词 + 视觉词堵死腿侧竖线**：
   - 全文禁用 `seam`、`seams`、`seamless`、`stitch`、`stitching`、`yoke`、`paneling`、`pocket`（一个都不出现）。
   - 必须加上纯视觉锁定句：`each leg is wrapped in one single unbroken tube of solid matte black knit with completely blank outer thighs and calves, zero vertical lines, zero ridges, zero dividing lines, and zero bands down the sides of the legs`。
   - 展示侧面曲线优先用**斜后 45° / 微侧角**代替死板正 90° 侧拍，绝不让手触碰大腿外侧或胯侧。
4. **动作自然稳健，不做复杂快速换腿**：日常走动、站姿转身、回头微笑、**稳健深蹲**、生活反差互动都可以做；禁止快速交替换腿、急促踩踏板提膝等复杂快速动作。
5. **高颜值、清爽均匀健康肤质 + 自然活人微动态**：彻底禁用 `uneven`、`skin texture`、`pores`、`dappled`、`blemishes`、`ordinary`、`plain-looking`、`smooth`。统一写 `attractive young American fitness creator, clear healthy even complexion, natural eye movement, quick blinks, a few loose flyaway strands at her temples`。
6. **iPhone 实拍光学物理锁（去 AI 广告/电影感）**：每次必写 `candid iPhone UGC at 30fps (not 24), rear 24mm lens at chest-to-eye height, smart HDR flat tone with lifted shadows, neutral white balance, deep focus, no bokeh, not cinematic, no color grade, subtle handheld digital stabilization micro-jitter, natural AF/AE breathing`。
7. **提示词写细致写透且不堆废话**：控制在 **3,500–3,950 字符**（严格低于 4096 上限），参考图分工、腿侧锁、硬切锁各只写一次且精确完整，禁用词 0 命中。

---

## 1. 脚本轮换（9×3 矩阵）+ 3 维度创意去重 + 转化钩子

每次出新片前先确定本条组合，避免连续几条套路雷同：

- **9 种心理结构**：
  1. 旧方法替代　2. 具体痛点解决　3. 连续场景流　4. 便利/少步骤　5. 行为改变　6. 结果先行好奇心　7. 共鸣问题　8. 买的真实理由/重构　9. 旧路 vs 新路
- **× 3 种转化骨架**：
  1. 直接带货推进　2. 证明先行演示　3. 全天/日常流程
- **3 维度创意去重硬指标（同 SKU 必检）**：
  - 相对近期已出样片，新方案**至少改变 3 个有意义维度**（场景、钩子/叙事机制、动作链、人群切入、视觉证明点等），且**必须包含「钩子/叙事机制」或「动作链」之一**，防止换汤不换药。
  - 每条交付同步附简短英文 POV / 后期字幕建议（配中文翻译），绝不写入原片画面。
- **挂车转化导向的「生活反差创意钩子」**：
  - 围绕美区 TikTok Shop 真实下单决策点（平替反差、卷边发亮旧裤淘汰、梨形腰臀不掉档、强光深蹲防透 `Sheer = No`、25" 脚踝利落不堆褶、久坐不勒腹、哑光不显廉价），用前 3 秒一秒看懂的视觉反差抓停滑，后接全身版型与实测动作兑现，拒绝脱离买点的纯文艺段子。
  - **12 月美区 300k+ 收藏率结论**：高收藏挂车瑜伽裤必须**全身看清版型 + 真实美式生活场景 + 具体生活理由/尺码锚点**；只拍大腿特写或人不穿裤子只讲折扣，收藏率极低（仅约 0.02%）。
- **轮换日志**：每次生成后追加到 `/workspace/video-workflow/script_rotation_log.md`，交付时标明所用结构。

---

## 2. 产品可见面合同、主证明六问与每镜五要素

写提示词前先过三道自检：

- **产品可见面合同（防幻觉串款）**：
  - 严格区分「商品页已确认」「参考图可见」「当前角度被遮挡」「未知」四类事实，**绝不从局部图脑补口袋、缝线或 Logo**。
  - **防串款红线**：7210 为**腰内暗袋**，7212/7213 才是**大腿外侧侧袋**，后者的参考图与素材绝不可混用到 7210。
- **主证明六问（防画面与口播脱节）**：
  1. 0–3 秒开头是否一眼关联商品与核心买点？
  2. 全片是否只证明**同一个主收益**（不堆砌卖点）？
  3. 画面动作是否让该收益肉眼可见（而非只靠嘴说）？
  4. 镜头结尾是否落在该收益已兑现的状态？
  5. 后期口播/字幕与画面动作是否证明同一件事？
  6. 删掉品牌名后，买家是否仍有明确进小黄车的理由？
- **每镜信息密度与五要素**：
  - 每镜只安排 **1 个主要事件 + 1 条主运镜 + 最多 2 个商品读点**。
  - 每镜写全五要素：① 主体（带参考图绑定）② 美式实景与道具 ③ 动作（起始 → 过程 → 完成，写清左右手脚与视线）④ 单一运镜 ⑤ 原始环境音；前一镜完成态自然承接下一镜起始姿态。

---

## 3. 光影、曝光与美式真实生活场景

- **高还原中性自然光优先（避开黄昏/蓝调混光坑）**：
  - 室内：平光中性顶灯 + 画外侧窗冷日光（画内不拍窗户，不加暖黄滤镜）。
  - 户外：明亮中性阴天漫射光（`bright neutral overcast daylight`）或干净中性日间光，避免黄昏/蓝调暗光压暗纯黑瑜伽裤、让肤色显塑料感；**禁止往脸上打斑驳树影**。
- **真实美式生活痕迹（Lived-in Narrative Clutter）**：用具体可信的美式住宅与日常细节替代空泛背景（米色地毯、推拉镜门衣柜、未铺平被子、脏衣篮、美式双车库门水泥车道、打开的 SUV 后备箱、美式超市货架、公园草坪、厨房岛台），拒绝棚拍样板间。
- **道具防 AI 乱码**：托特包、保温杯、咖啡杯、罐装水、衣物等一律写 `plain unmarked`。

---

## 4. 禁用词清单（提交前必跑脚本检查 0 命中）

- **缝线诱发词**：`seam`、`seams`、`seamless`、`stitch`、`stitching`、`paneling`、`yoke`、`pocket`
- **脸部发丑/坑洼词**：`uneven`、`skin texture`、`pores`、`dappled`、`blemishes`、`ordinary`、`plain-looking`
- **慢动作与摆拍词**：`slowly`、`gently`、`smooth`、`smoothly`、`relaxed`、`softly`、`gracefully`、`drifting`、`stance`（含 `distance`）、`shifts her weight`、`small nod`、`one continuous shot`
- **假人/空泛画质/制作备注词**：`Blender`、`render`、`mannequin`、`placeholder`、`8K`、`masterpiece`、`hyperrealistic`、`Make it realistic`、`add a title card later`、`narration goes here`

---

## 5. 15 秒 4 镜头整帧硬切分镜骨架（默认）

- **Shot 1（0–3.5s，强反差或强身材钩子）**：第一秒直接亮出生活反差动作或后侧四分之三饱满曲线，立刻抓停滑。
- **Shot 2（3.5–7.5s，硬切真实生活动作证明）**：`Hard cut to` 换美式真实场景与景别，配稳健深蹲、弯腰互动或正常步态，证明高腰不卷边与纯黑不透。
- **Shot 3（7.5–11.5s，硬切斜后 45° 曲线与无竖线展示）**：`Hard cut to` 斜后四分之三角度，稳健走动/上台阶/转身，清晰展现饱满翘臀与整片纯黑哑光裤腿。
- **Shot 4（11.5–15.0s，硬切自然互动收尾）**：`Hard cut to` 明亮生活场景中近景/全身，自然眼动、轻眨眼、回头微笑，留住商品与好状态干脆收尾。
- **双臂双手无冲突**：每镜写清左右手各自位置，防止多手畸形。

---

## 6. 口播、字幕与音频规则

- **纯环境音（默认原片）**：只写具体真实 iPhone 录音环境音（脚步声、布料落篮、开关门、微风）并加 `No speech, no music.`。
- **后期带货文案/口播公式**（约 $25 低客单快决策逻辑）：**口播点名人群 → 可核对事实 → 一个主证明 → 口播橙色购物车 CTA**；标题 ≤ 45 字符；口播词数约为（时长 − 1.2 秒）× 语速；不含虚假稀缺与竞品点名；**交付时必附中文翻译**。

---

## 7. 参考图精简、职责绑定与平台标签

- **宁少勿杂（仅喂 2 张干净图）**：内置视频生成固定使用 `7210_black_side_view_08.jpg`（`<IMAGE_0>`）+ `7210_black_back_view_06.jpg`（`<IMAGE_1>`）。
- **输入顺序 + 职责句（必写）**：提示词开头声明 `<IMAGE_0>` 锁定 25 英寸九分裤轮廓、宽平高腰头与纯黑哑光针织，`<IMAGE_1>` 锁定后腰轮廓与背面贴合度；不继承原图背景与姿势，且高腰头为完整无竖线的纯黑一条。
- **平台标签**：内置视频生成 / Grok Fal 1.5 用 `<IMAGE_0>`、`<IMAGE_1>`；Grok 官方接口用 `<IMAGE_1>`；Muse Video 2 用 `@Image1`、`@Video1`、`@Audio1`。

---

## 8. 同行爆款拉片纪律与本地参考资料

- **拉片证据纪律**：先完整看片再抽帧；只有真实剪辑切点才算新镜头；单段控制 ≤ 3 秒；切点两侧都核对；声音绝不脑补；严格区分 `observed` 与 `inferred`，用 **`LOCK / REPLACE / ADAPT / REMOVE`** 拆解后按 **`产品 → 物理结构 → 穿着/交互机制 → 动作`** 重建 7210 动作并套用第 0 节全部红线。
- **核心资料索引**：
  - 真实感与提示词复盘：`/workspace/video-workflow/prompt_craft_synthesis_2026-12-31.md`
  - 7210 美区转化脚本库：`/workspace/video-workflow/7210_creative_contrast_ideas_2027.md`
  - GitHub 知识库全量审计：`/workspace/video-workflow/github_repo_full_audit_2026-12-31.md`
  - 12 月美区 300k+ 爆款拆解：`/workspace/cloud-library/tiktok-us-womens-apparel/2026-12/ANALYSIS.md`
  - Atelier-Canvas 通用方法论：`/workspace/video-workflow/atelier_canvas_distilled.md` 与 GitHub `guides/atelier-canvas/`

---

## 9. Colorfulkoala 7210/7211 专属硬规则、尺码话术与销量参考

- **尺码与话术红线**：
  - 尺码 XS–XXL（XXL 仅 US 14），**不是真正大码，严禁说 `plus size`**。
  - 内长 25"/28"：尺码表写 25" 适合 5'4" 以下，**不是真正 petite，不要硬推 `for short girls`**，应表述为「25 英寸九分裤长在 5'4" 及以下身高刚好到脚踝上方、不堆褶」。
  - **AI 人物严禁说个人亲身经历式话术**（如「我穿了一年/我囤了三条」），改用可核对的版型与实测事实。
- **店铺销量与颜色优先级（9/1–12/7 数据）**：
  - 全店 8,591 件，7210/7211 三个链接合计约占 56%（原链接 48.1%）。
  - 7210 主力色为 **Black（58.5%）**；第二梯队为 Dark Carbon（8.8%）、Espresso（7.4%）、Cocoa（5.9%）；注意 Eclipse（9.9%）与 Cocoa（7.0%）退货率偏高。
- **人物颜值与丰满塑形**：25–28 岁自然耐看、肤质清爽的欧美健身女达人；正向写透丰满曲线：`hourglass athletic build with a narrow waist, noticeably full wide hips, prominent round lifted glutes, and toned thighs`，配长度止于高腰上方的修身短款上衣突出腰臀差。
- **生成与交付底线**：
  - 默认使用**内置视频生成**，不调用外部付费 API；不未经要求多生成视频。
  - 提示词写好直接生成，**不做交付前逐帧质检**；原片零水印、零字幕、零贴纸、零屏幕文字。
  - 成品**同步发到聊天并归档到用户 Mac** `/Users/colorfulkoala/Desktop/素材库/视频/<MMDD>/`（北京时间日期），**文件夹里只放 `.mp4` 视频文件**；后期可选英中字幕、口播翻译与 **AIGC 标签提醒**发在聊天里。

---

## 10. 斑点蛙（Bandianwa）Muse 渠道实操规则（仅按需启用）

- 除非用户明确要求使用外部 API，否则不调用斑点蛙接口、不消耗积分。
- 启用时：`qnmx-Muse` 仅串行跑 10 秒；M2.0 临时渠道用于长片/高细节；提交前先 `quote_video` 核对积分。
