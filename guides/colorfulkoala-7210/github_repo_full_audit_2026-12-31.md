# GitHub 知识库全量通读审计（lawrenceburton452645-code/- · main）

- 审计日期：2026-12-31（北京时间）
- 仓库版本：main 最新提交 `a3a73f4`（12 月美区爆款目录同步那次提交）
- 读取方式：目录树和目录列表走 GitHub MCP（`user-GitHub-xai` 的 `get_repository_tree` / `get_file_contents`）；MCP 单次返回在约 20 KB 处截断，所以文件正文改从同一仓库 main 分支的公开 raw 地址下载到本地镜像 `/workspace/video-workflow/github_repo_audit_src/` 后逐份阅读。**没有做 git clone**，没有推送，没有生成视频，没有改 Mac 文件。
- 覆盖范围：仓库共 **594 个文件**，其中文本类（md/txt/csv/json/py/ps1/js/html/css/yaml 等）**540 个，已全部下载**（540/540，0 失败）；其余 54 个是图片（根目录 ref_form 抽帧、contact sheet 等），不属于文档。

## 0. 一句话结论

这个仓库其实是**两个项目叠在一起**：根目录、`skills/`、`reference_library/`、`docs/`、`deliveries/` 是 2026-10 的 **CHALOVELO 情趣内衣/睡衣** AI 视频项目（大码 25+ 女性、小猫居家、一镜到底偏好）；`colorfulkoala-grok-video/` 才是 12 月的 **Colorfulkoala 7210** 工作区。之前我们主要读了 `guides/` 和 7210 技能，漏掉的恰恰是 CHALOVELO 那一半里的方法论（AGENTS.md、飞书/即梦/Gem 摘要、创意去重、真实感基线），以及 Colorfulkoala 产品库里的**全 SKU 矩阵、销量、尺码/人群边界**和 12 月初的同行爆款拆解。

---

## 1. 仓库完整清单

| 顶层 | 文本文件数 | 内容 |
|---|---:|---|
| 根目录 | 13 | `AGENTS.md`(35.7KB)、`README.md`、`feishu_ai_video_tutorial_reference.md`、`feishu_gem_agent_prompt_reference.md`、`jimeng_video_reverse_reference.md`、`muse-official-examples-prompts.md`、`video-prompt-logic-and-official.md`、`grok-editor-video-使用说明.md`、`reference_video_structure_cat_lifestyle.md`、`product_data_chalovelo.md`、`product_library_chalovelo.json`、`product_sizing_guide_chalovelo.md`、`sku001-red-v2-delivery.md` |
| `colorfulkoala-grok-video/` | 162 | Colorfulkoala 工作区：README、BINARY_SKIPPED、产品库、模板库、销量 CSV、Instagram 复刻、muse-docs(7)、muse7210_1223/1224、skill(5)、video-workflow 各批提示词、同行爆款、爆款拆解 |
| `reference_library/` | 151 | 外部参考库索引 + 6 份摘要 + 104 份 Gemini Gem 原文 + Gem 导入扩展源码(12) + superVideoGenarateFactory2.0 草稿源码(29) + 补充提示系统原文(3) |
| `skills/` | 133 | `chalovelo-tiktok-video`（SKILL + 18 份 references + 3 份 supplemental-raw + 104 份 template-library）、`grok-editor-video`、`tiktok-video-appeal` |
| `deliveries/` | 21 | CHALOVELO SKU001 等 6 个批次的 README/交付说明/参考图清单/质检记录 + 015/056/001 上身合成提示词优化包(46KB) |
| `docs/md-export/` | 10 | 2026-10-13 的全量文本归档：00 导航、01 规则、02 Skill、03 参考资料、04 批次提示词与交付(216 份原稿)、05 外部原稿与安装快照、06 路径清单、07 索引、08 校验、单文件版(7MB，收录 652 份文本) |
| `guides/` | 9 | 索引、ai-video-realism(2)、atelier-canvas(2)、tiktok-us-womens-apparel/2026-12(4) —— 之前已读 |
| `tiktok-capcut-full-workflow/` | 13 | Windows PowerShell 版：README、capcut-draft SKILL + 8 脚本、tiktok-voiceover-sop SKILL、make_review_proxy |
| `tiktok-capcut-workflow/` | 28 | `original-windows/`（与 full-workflow 完全相同的副本）+ `mac-python/`（Python 移植版 README、10 脚本、2 份 skill 草稿） |

### 1.1 重复文件（按 SHA-256 比对）
- 104 份 Gem 原文在 `reference_library/gemini_gem_agents_raw/` 与 `skills/chalovelo-tiktok-video/references/template-library/` 完全相同。
- 根目录飞书两份、即梦、小猫结构、Gem 目录分别与 skill references 下的 `method-feishu-video.md`、`method-feishu-agents.md`、`method-jimeng-reverse.md`、`format-cat-lifestyle.md`、`template-catalog.md` 相同；`skills/.../project-rules.md` 基本就是 AGENTS.md（只差路径写法）。
- 产品库 13 个 SKU 的根目录 md 与各自子文件夹 md 完全相同。
- `tiktok-capcut-workflow/original-windows/` 与 `tiktok-capcut-full-workflow/` 完全相同。
- `guides/ai-video-realism/` 与 `colorfulkoala-grok-video/video-workflow/guides/ai-video-realism/` 相同。
- `docs/md-export/` 是以上内容的合并归档，没有独立新内容；04 里多出的是 CHALOVELO 各批次的完整提示词、concepts.json、任务记录。

### 1.2 根目录文档逐份要点
- **AGENTS.md**：CHALOVELO 项目长期规则。权威顺序：用户当前指令 > TikTok Shop 商品链接（客观事实）> AGENTS.md > 本地产品图/上身图 > 飞书/即梦等外部方法。尺码：链接尺码优先，身高用 in、体重用 lb，并注明是否官方映射。任务分类 10 类。挂车图文 3–5 张（默认 4），封面钩子→完整上身→已核实细节→生活收尾。产品证明：先建“可见产品合同”，每条只做一个主证明，链条为“已核实事实→生活摩擦/选择/好奇→产品介入→可见结果→同场收尾”；微笑、口播、价格、特写本身不算证明。反解规则：完整视频是动态事实来源，抽帧只证明静态事实；Shot 只由真实剪辑产生；控制段 ≤3 秒；动作写起止状态；摄影机状态链；切点两侧核对；声音不脑补；参考图只替换授权属性。默认视觉基线：iPhone 15 手持、真实皮肤纹理（毛孔、细纹）、25+ 大码女性、族裔轮换 Latina/White/Black、不选东亚面孔、具体美式环境、有来源的光。强制三块：人物细节、背景细节、光线细节。格式 A 生活试穿 12–15 秒 / B 近景 fit 8–10 秒 / C 上身样品+折叠多色。前 1–3 秒钩子。默认中文提示词。默认负面词。安全：明确成年人、不露骨。Grok 接入：1–7 张图、1–15 秒、4096 字符、提交一次不自动重提。
- **feishu_ai_video_tutorial_reference.md**：飞书《AI 视频生成保姆级教程》摘要。总流程 Gemini 写脚本分镜 → image2 出图 → Omni 出视频。通用框架：风格/场景/人物/动作。镜头语言库（slow pull back、tracking、top-down、low angle tilt up、handheld slight shake、static locked off）。动作结构 Hook→Solution→Trust/CTA。14 个品类模板逐个给出“本项目适配”（情绪转折、变量化模板、短时微动作、光线前后对比、路径式展示、0-3/3-10/10-15 时间轴、评论/教程、8 秒短片更稳、标题 SEO）。内部提示词骨架与提炼：8–15 秒更稳，产品细节锁定。
- **feishu_gem_agent_prompt_reference.md**：8 段提示词骨架；“产品事实→生活摩擦→产品介入→可见结果→同场收尾”和主证明六问；**产品可见面合同**（链接确认 / 图片可见 / 被遮挡 / 未知，不由局部图补造口袋、Logo、裁片）；产品视觉 DNA 与防变形状态链（初始→接近→轻触→布料响应→离开后的稳定状态）；首帧只写 0 秒状态；迁移兼容四级（同品类学动作，跨品类学结构）；批量防同质化维度；提示词压缩原则；不采用清单（虚假稀缺、危险冲突、羞辱、UI/字幕）。
- **jimeng_video_reverse_reference.md**：任务深度路由（理解/单维/结构/完整拉片/复刻迁移）；动态 vs 静态证据；读取密度（1 fps 基础、切点前后 3–5 帧、快动作 8–12 fps、亚秒 12–24 fps）；Shot 与 Control Span；动作与多主体绑定；摄影机状态链；转场桥接；连续性；声音证据；参考图替换边界；完整反解输出格式；交付前 10 项检查。
- **muse-official-examples-prompts.md**（2026-12-24）：说明 Muse **没有官方提示词库**；收录的官方示例是订房、数独、咖啡机教程、食物标注、瑜伽分析等助手类任务，以及效率/财务/健身/购物/小企业场景的改写模板；通用公式“目标+对象+时间+数量+限制+输出方式+需批准步骤”。**与视频提示词关系不大。**
- **video-prompt-logic-and-official.md**（2026-12-29）：第一部分是小极为 7210 写提示词的逻辑：先定产品事实；9×3 轮换；按价格档位（7210 约 $25 低客单：强钩子→快速露产品→核心视觉结果→一个最强购买理由→1–2 支撑点→真实促销→强 CTA）；消费者视角文案（禁卖点串联、画面证明/文字关键词/口播讲为什么、标题 ≤45 字符、8 类 CTA、口播词数≈(时长−1.2)×语速）；开场 1–2 秒先给丰满曲线和腰线；证明镜头必须能证明口播；7210 硬约束与已知错误清单；省消耗规则（只生成一次、不自动重试、单镜头瑕疵先零生成修复）；写法顺序；成片检查。第二部分是 Muse Video 2 官方事实（单条最长约 30 秒、一次最多 6 条、输出不是逐帧执行分镜）与第三方写法。
- **grok-editor-video-使用说明.md**：Windows 中转脚本，1–7 张图、每张 ≤5MB、合计 ≤12MB、提示词 ≤4096 字符、1–15 秒、720p 9:16，预算公式，token 换行修复。
- **reference_video_structure_cat_lifestyle.md**：两条约 11 秒美式厨房+小猫参考视频拆解，三个可复用模板（拿杯+猫近镜头、冰箱取饮品+猫绕脚、猫先制造悬念）。
- **product_data_chalovelo.md / product_sizing_guide_chalovelo.md / product_library_chalovelo.json**：见第 4 节。
- **sku001-red-v2-delivery.md**：CHALOVELO 001 红色 15 秒单镜头修订记录，两张参考图分工。

### 1.3 reference_library 与 skills
- `reference_library/README.md`：104 份 Gem、导入扩展、Super Video、补充提示系统、挂车图文的索引与边界。
- `gemini_gem_agents_catalog.md`：104 份模板分 A/B/C 三级。A 级（优先）：23 海外服饰专场、26 女装博主带货、27 女装服饰店、37/38 服装 UGC 分镜、49 服饰形象、59 鞋服配饰、67 女装上衣三段式、77 服装感官动作驱动、16 防变形、34 15s 混剪、46 第一人称、48 第三人称朋友开头、35/36/93/94 复刻与迁移。B 级：UGC 开箱、仓储商场、对比证明类。C 级：饥饿营销/哄抢、危险事故、卖惨羞辱。
- 104 份原文：逐份看了文件名、标题和开头；A 级服装类（23、26、37、38、67、77）与评论回复(8)抽读了正文。共性：先问目标国家和数量、15 秒三分镜、口播与动作同步、纯中文提示词、无字幕、批量去同质化；大量模板依赖价格漏洞/断货等煽动钩子，属于 C 级风险。
- `github_super_video_workflow_reference.md`：三条路线（参考迁移 / 原创强 Hook 分镜 / 分镜转视频）、连续性、参考图组织、QC。
- `supplemental_prompt_systems_reference.md` 与 3 份原文（custom-timeline-1.3、prompt-architect-2026、reverse-analysis-final）：自定义时间轴、反推替换、Skill 设计。
- `feishu_tiktok_shoppable_photos_reference.md`：挂车图文方法。
- `video-creative-history.md`：CHALOVELO 001 在 10-10 至 10-12 的创意指纹记录（镜面擦拭、开衫比较、猫抢镜、绿叶遮挡、抽屉手机等开头）。
- `skills/chalovelo-tiktok-video/SKILL.md`：路由、按需加载、产品合同、视频/图文设计、视觉基线、模板安全使用、质检门（款式/颜色/材质/件数错误为 P0）、输出（提示词 + 独立 POV + 发布文案）。
- `natural-live-action-baseline.md`：人物（自然不对称、视线由动作驱动、小的时间瑕疵）、背景（前中后景、生活痕迹、非样板间）、光线（单一主光源、方向、衰减、接触阴影、手机动态范围）、手机拍摄质感、自然表演、小猫连续性、真实感否决清单。注意其中“皮肤毛孔”写法与 12/28 之后的 7210 规则冲突。
- `creative-diversity-and-post-copy.md`：每条另附 POV 与发布文案；参考图清单写文件名、路径、用途、适用时间段；**创意指纹去重：同一 SKU 新方案相对近期方案至少改变 3 个有意义维度，且必须包含 Hook/叙事机制或动作链之一**；维护创意历史。
- `output-templates.md`、`task-options-and-routing.md`、`source-manifest.md`、`method-*`：输出模板、任务路由、来源清单和方法摘要。
- `skills/tiktok-video-appeal/`：TikTok 视频违规申诉材料准备（不代提交）。

### 1.4 tiktok-capcut 工作流
- 全流程：UGC 脚本 → ElevenLabs 配音 → 带时间码 480p 代理动态看片 → CapCut 多时间线（配音、双轨中英字幕、0–3.5 秒上方钩子标题、变速、关键帧缩放、本地音效）→ 动态审片。
- `tiktok-voiceover-sop`：事实隔离（主观可以强，客观不能编）；低/中/高客单三套说服引擎；消费者视角、6 种便利形式、禁卖点串联、画面/文字/口播分工；9×3 矩阵和 3 个已验证原型；标题 ≤45 字符（争议对比型或明确利益型）、Shop 标题 ≤30 字符、8 类 CTA、结尾 4–8 秒用满足感+CTA 填满；4 个已校准男声音色与语速；审片铁律：不能只看静态拼图，>8MB 原片先转 ≤4MB 代理，交付前带音轨从头看完。
- Mac Python 版：支持 draft_info.json / draft_content.json，加密草稿拒绝编辑，不覆盖同名草稿；明确“默认交付的原始 AI 视频不加字幕、贴纸、标题或水印；只有用户明确要求后期时才加”。

### 1.5 deliveries
CHALOVELO SKU001 的 6 批（10 条 15 秒、纯展示、创意开头、US UGC、ACTIVE、TALK）交付与质检：记录了丝袜网纹被简化、模型额外加动作、溶解、审核拒绝等情况；质检用约 1 fps 联系表，并声明不等于逐帧审核。`Grok_015_056_001_提示词优化包`：区分失败类型、每张参考图只承担一种职责、三款商品合同、局部修复词每次只选一条、验收与停止规则（一两处可修复偏差允许一次定向修复，大面积漂移就停）。

### 1.6 colorfulkoala-grok-video
- `colorfulkoala/`：shop.md、7210 颜色销量、全店各款销量、产品库（14 个链接）、模板库（7210 模板 ABC、12-09 新增 5 条）、Instagram Reel 复刻（逐秒拆解、54KB 分镜提示词、出片记录、16 个 txt）。
- `skill/`：仓库里的 model-fit 是 **2026-12-24 版**（约 10 秒 1–2 节拍、开场中近景、多角度参考图、斑点蛙渠道规则），早于 12-30 本地升级版；`colorfulkoala-grok-video` 仓库版 21.8KB，本地 12-30 版 9.9KB。
- `muse-docs/`：Muse Video 2 官方文档、官方 prompting best practices（标签分工、只写看得见听得到的、正向描述、no speech/no music、约 10 秒甜点、长片容易漏镜乱序）、fal 真实感短语库、第三方 wiki 指南。
- `video-workflow/`：12-08 至 12-22 各批 7210 提示词与字幕建议存档、7210 参考图指南（12-22）、通用提示词规则模板、Grok 提示词调研（12-08）。
- `同行爆款/`、`爆款拆解/`：12-07 的 54 条同行拆解、12-09 新增 5 条、单条 7711195204937616671 拆解。

---

## 2. 之前没有内化的关键内容

1. **创意去重有量化标准**（creative-diversity-and-post-copy）：新方案相对近期方案至少改 3 个有意义维度，且必须包含 Hook/叙事机制或动作链之一；只换形容词、族裔、道具不算新创意。我们现在只记录 9×3 组合，没有比较 Hook、动作链、镜头路径、收尾。
2. **交付三件套 + 参考图清单**（同上）：每条提示词另附英文 POV 和发布文案；参考图清单写准确文件名、用途、适用时间段。我们目前只在聊天里给后期字幕建议。
3. **产品可见面合同与证据分级**（AGENTS / 飞书 Gem 摘要）：区分链接确认、图片可见、遮挡、未知；不从局部图补造口袋、Logo、裁片；页面结构化字段 > 卖家正文 > 标题 > 图片。Colorfulkoala 产品库正是按这个分级标注来源的。
4. **主证明闭环与六问**（飞书 Gem 摘要）：一个主证明；开头、产品动作、结尾、口播必须证明同一件事；微笑和口播不算证明。这能直接检查“标签写了结构但画面只是走路”的问题（12/30 商超片就有这种情况）。
5. **强制人物/背景/光线三块 + 真实感基线**（AGENTS、natural-live-action-baseline）：光源位置方向、衰减、接触阴影、手机动态范围、视线由动作驱动、小的时间瑕疵、背景前中后景。其中“皮肤毛孔/不均匀肤色”与 12/28 后规则冲突，只能吸收光线和表演部分。
6. **反解证据纪律**（即梦）：先完整看片再抽帧；Shot 只由真实剪辑产生；控制段 ≤3 秒；切点两侧核对；声音不脑补。适合以后拉片，但不改变“不做交付前逐帧质检”。
7. **7210 的人群与尺码边界**（同行爆款拆解 12-07）：7210 尺码 XS–XXL，XXL=US14，**不是真正的 plus size**，不能说 plus size / up to 30W；内长 25"/28"，更适合 5'3"–5'7"，**不是真正 petite**，不要硬写 for short girls；尺码表注明 25" 适合 5'4" 以下，28" 适合 5'4"–5'8"。AI 人物不要说个人经历式的话（穿了 3 年、瘦了多少磅）。
8. **同行爆款的转化规律**（12-07 / 12-09）：开头 0–3 秒点名人群 + 一个可验证事实；卖点高频词是无前缝、黄油般柔软、深蹲不透、高腰收腹、口袋；有“平替/不再买贵的”逻辑；结尾明确 orange cart；高播放不等于高互动，多条带 `is_ad`，不能只按播放挑模板。模板 B（收腹口播）优先，A（内长选择）次之，C（静音 10 秒）只做跑量。12-06 备注：掀上衣露腰会生成假前缝，改为手指轻点腰头。
9. **Grok 提示词调研（12-08）**：提示词先经过改写 LLM；长否定清单基本被忽略，改写成正向结束状态；参考图写“继承/不继承”；固定产品信息只写一次；产品细节按部件正向描述。注意其中“一次生成只做一个镜头、目标 1,200–2,500 字符”已被 12/28 之后“3–4 镜硬切、3,400–3,850 字符”的要求取代。
10. **Muse Video 2 官方指南**（muse-docs）：只描述看得见听得到的内容；制作备注会被画进视频；不说话要写 no speech；约 10 秒是质量和听话程度的甜点，长单条容易漏镜、加切、乱序；同一请求重复发送结果不同。
11. **CapCut/配音 SOP**：后期流程和审片代理方法完整；但与当前“原始 AI 视频零字幕、日期文件夹只放 mp4、不做交付前逐帧质检”并行时，只能作为用户要求后期时的工具。
12. **仓库技能版本落后**：仓库中的 model-fit / colorfulkoala-grok-video 是 12-24 版，和 12-30 本地升级版不同步（本次未推送）。

---

## 3. Colorfulkoala SKU 矩阵与 7210 颜色销量

### 3.1 店铺
Colorfulkoala TikTok Shop (US)，Shop ID 7495314338951826092，Verified DTC seller。数据范围：订单 2026-09-01 ~ 2026-12-07（太平洋时间），排除已取消。全店 49 个商品链接合计 **8,591 件、约 $180,949**。商品页价格被打码（$2*/$3*），产品库没有记录具体售价。

### 3.2 销量前 14 个链接

| 排名 | 款号 | 商品 ID | 简称 / 关键结构 | 件数 | 占全店 | 近30天 | 退货率 | 主力颜色前 3 |
|---|---|---|---|---:|---:|---:|---:|---|
| 1 | 7210/7211 | 1730207819356213554 | 无前缝高腰紧身裤（内袋），原链接；Dreamlux 81% 尼龙+19% 莱卡；25"/28" | 4,133 | 48.1% | 1,391 | 3.7% | Black 58.5%、Dark Carbon 8.8%、Espresso 7.4% |
| 2 | 7221 | 1731026394568233266 | 21" 七分，无前缝，腰头隐藏口袋，娇小身材 | 1,493 | 17.4% | 340 | 3.2% | Black 87.5%、Blue Ink 3.9%、Roasted Chestnut 3.8% |
| 3 | 7212/7213 | 1730451949946507570 | 高腰紧身裤，**大腿外侧侧袋**，无前缝 | 1,295 | 15.1% | 236 | 5.9% | Black 41.5%、Cocoa 25.3%、Espresso 15.2% |
| 4 | 7210/7211 | 1731345767941574962 | Body-Fit 链接（同款号第二链接），内袋 | 651 | 7.6% | 304 | 3.8% | Black 54.8%、Dark Carbon 9.8%、Blue Ink 7.1% |
| 5 | 7860 | 1729758083991245106 | Essential 高腰紧身裤，侧袋；75% 涤纶+25% 氨纶 | 187 | 2.2% | 16 | 4.3% | Black 65.8%、Navy 19.8%、Charcoal Grey 14.4% |
| 6 | 7515 | 1731703957257949490 | 27.5" 微喇，无前缝，无口袋；成交均价异常约 $2 | 159 | 1.9% | 55 | 1.3% | Black 39.0%、Plum Red 18.2%、Espresso 13.8% |
| 7 | 7560/7561 | 1732454925700665650 | 提臀褶皱紧身裤，Sculptiva 76% 尼龙+24% 莱卡 | 72 | 0.8% | 12 | 2.8% | Black 44.4%、Espresso 12.5%、Eclipse 11.1% |
| 8 | 7003/7004 | 1729440590065471794 | Dreamlux 紧身裤，前腰头隐藏口袋 | 70 | 0.8% | 21 | 5.7% | Black 87.1%、Blue Ink 4.3%、Cocoa 2.9% |
| 9 | 7210/7211 | 1731391455434543410 | 浅色系列链接，只卖浅色/彩色，无黑色 | 57 | 0.7% | 29 | 1.8% | Ceramic Green 21.1%、Pine Grove 21.1%、Roasted Chestnut 17.5% |
| 10 | 7516 | 1731539942328668466 | 29.5" 微喇，无前缝，无口袋 | 56 | 0.7% | 22 | 7.1% | Black 35.7%、Plum Red 17.9%、Espresso 14.3% |
| 11 | 7825B | 1729762042158354738 | 收腹无脚紧身裤，隐藏腰袋；73% 尼龙+27% 氨纶 | 53 | 0.6% | 11 | 1.9% | Black 88.7%、Olive Green 5.7%、Charcoal Grey 1.9% |
| 12 | 7227 | 1731224288782160178 | 21" 七分，侧袋，无前缝 | 49 | 0.6% | 6 | 14.3% | Black 36.7%、Grey Camouflage 14.3%、Espresso 12.2% |
| 13 | 7092/7093 | 1729476233908293938 | 喇叭裤 29.5"/31.5"，无口袋 | 35 | 0.4% | 10 | 17.1% | Black 94.3%、Dark Carbon 2.9%、Olive 2.9% |
| 14 | 6100/6101 | 1732815093337461042 | Thelora Lite 轻薄加绒，无前缝 | 31 | 0.4% | 31 | 6.5% | Black 48.4%、Dark Carbon 22.6%、Espresso 16.1% |

要点：
- 7210/7211 三个链接合计 4,841 件，约占全店 56%。
- 口袋位置最容易串款：7210/7211 是内袋；7212/7213、7227、7860 是大腿外侧侧袋；7221、7003/7004 是腰头隐藏口袋；7825B 是隐藏腰袋；7515/7516/7092-7093 无口袋。7212/7213 的侧袋素材不能用到 7210。
- 不要说的：7210 不能说侧袋、加绒保暖、XXS、具体价格；浅色系列不能说浅色不透，也不能用黑色镜头；7515 成交价异常不要说价格。

### 3.3 7210 颜色销量（原链接，9/1–12/7）

| 颜色 | 件数 | 占比 | 退货率 | 销售额 |
|---|---:|---:|---:|---:|
| Black | 2,418 | 58.5% | 3.0% | $53,271.40 |
| Dark Carbon | 362 | 8.8% | 3.9% | $7,383.93 |
| Espresso | 307 | 7.4% | 3.6% | $6,313.30 |
| Cocoa | 242 | 5.9% | 7.0% | $5,055.31 |
| Blue Ink | 178 | 4.3% | 3.4% | $3,463.34 |
| Plum Red | 154 | 3.7% | 5.2% | $2,909.58 |
| Roasted Chestnut | 141 | 3.4% | 5.7% | $2,040.30 |
| Dark Jasper | 105 | 2.5% | 3.8% | $1,653.11 |
| Mulberry Purple | 98 | 2.4% | 3.1% | $1,377.03 |
| Eclipse | 81 | 2.0% | 9.9% | $1,492.58 |
| Ceramic Green | 47 | 1.1% | 0.0% | $254.29 |
| 合计 | 4,133 | 100% | 3.7% | $85,214.17 |

- **黑色占 58.5%**，是绝对主力，继续以黑色为主拍是对的。第二梯队是 Dark Carbon、Espresso、Cocoa（合计约 22%）。
- 退货率偏高的颜色：Eclipse 9.9%、Cocoa 7.0%。
- 尺码分布：XS 13.8%、S 25.5%、M 28.5%、L 17.6%、XL 9.2%、XXL 5.5%。内长：25"（7210）62.5%，28"（7211）37.5%。
- 页面累计 40,744 sold，4.8 分 / 2,051 条评价。

### 3.4 7210 产品细节与规则演变
- 12-08 官方黑图与实拍：纯黑哑光、宽高腰、后腰 V 形、后腰小圆 logo 为**银白色反光烫印**；实拍样品是灰褐色，不是黑色。
- 12-18 纠偏：大腿外侧无口袋、无外侧缝线，只有大腿内侧缝。
- 12-28 之后 Jinlong 进一步要求“腿上不要出现缝线”，提示词禁用 seam/seamless 等词。旧资料里“内侧缝正常”“写 seamless outer thighs”的写法已被取代。
- Instagram Reel DgXdm46JLai 复刻：原片 24.4 秒、13 个镜头、纯音乐，卖点是加绒和侧袋，7210 都没有；复刻分三段生成，出现过臀部特写、深蹲变形、裤子变蓝、溶解重影。

---

## 4. CHALOVELO 与 Colorfulkoala 的关系
- CHALOVELO 是另一个美区 TikTok Shop 店铺（店铺 ID 7494165899525326509），卖大码蕾丝/缎面内衣与睡衣，SKU 001、033、063、045、015、056、032。
- 仓库最初就是“情趣内衣ai视频生成”项目；12 月才加入 Colorfulkoala 工作区和 guides。BINARY_SKIPPED 写明上传 Colorfulkoala 资料时“按要求排除”了 Chalovelo 资料，但根目录原有的 Chalovelo 文件仍保留。
- 可迁移的是方法论（产品合同、可见面、主证明、反解、去重、真实感）；不可迁移的是选角（大码、plus-size 2XL、66 in/187 lb）、小猫居家格式、内衣安全边界，以及“一镜到底优先”的偏好。

---

## 5. 建议下一步纳入技能/流程的内容（已对照 12/28–12/31 新规则）

| 建议 | 来源 | 与新规则的关系 |
|---|---|---|
| 在轮换日志里加“创意指纹”：Hook 事件、动作链、场景、主证明、镜头路径、收尾；新方案至少改 3 个维度且含 Hook 或动作链 | creative-diversity-and-post-copy | 不冲突，是对 9×3 轮换的补充 |
| 每条交付附英文 POV + 发布文案（聊天里发，不放进 Mac 日期文件夹） | 同上 | 不冲突；文件夹仍只放 mp4 |
| 写分镜前做“主证明六问”，交付标签必须和画面实际证明一致 | 飞书 Gem 摘要 | 不冲突 |
| 产品事实按证据分级引用产品库，口袋/Logo/结构不从局部图推断 | AGENTS、产品库 | 不冲突；继续零 seam 词和腿侧视觉锁 |
| 光线块写光源位置、方向、衰减、接触阴影 | AGENTS、natural baseline | 只吸收光线部分；**不要**恢复毛孔、不均匀肤色、真实皮肤纹理 |
| 脚本避免 plus size、for short girls、个人经历式口播；尺码锚点用 25"/28" 与 5'4" 身高线 | 同行爆款拆解、产品库 | 不冲突；之前创意库第 5 条“小个子 25 英寸”需注意不要写成 petite 专属 |
| 口播结构参考：点名人群→可核对事实→一个主证明→橙色购物车 CTA；标题 ≤45 字符 | 同行爆款、voiceover SOP、video-prompt-logic | 不冲突；价格未确认不写价格 |
| 黑色为主，必要时用 Dark Carbon / Espresso / Cocoa 做颜色拓展 | 颜色销量 | 不冲突 |
| 拉片时用 Shot/控制段、切点两侧核对、声音不脑补 | 即梦 | 仅用于分析参考视频 |
| 把 12-30 升级版技能同步到仓库 | 仓库版本落后 | 需 Jinlong 同意后再推送 |

**不要回退的旧写法**：一镜到底/少量剪辑优先、开场强制中近景、约 10 秒 1–2 节拍、1,200–2,500 字符上限、写毛孔和真实皮肤纹理、提示词里写 seamless/seam、交付前逐帧质检、斑点蛙外部 API。

---

## 6. 阅读深度说明
- 完整通读：根目录 13 个文本文件、reference_library 的 6 份摘要与索引、chalovelo skill 及其核心 references、CapCut 两套 README 与 voiceover SOP、deliveries 的 README/质检、Colorfulkoala 产品库 index 与 14 个 SKU 的结构/注意事项、销量 CSV、Instagram 复刻拆解与出片记录、同行/爆款拆解结论、muse-docs 关键章节、Grok 调研结论。
- 104 份 Gem 原文：逐份核对文件名、标题、开头与目录分级，A 级服装类和评论回复类抽读正文；它们的可用方法已由目录和摘要归纳。
- docs/md-export：读了导航、校验，并列出 01–05 与单文件版内嵌的全部原稿清单，确认是其他文件的合并归档。
- 脚本（py/ps1/js）与 JSON：核对用途和结构，没有逐行审代码。
- 图片文件未读（非文档）。
