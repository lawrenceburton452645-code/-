# 别人用 Grok 怎么写提示词：调研报告（2026-12-08）

- 起因：你 12 月 8 日说"去找找别人用grok怎么写提示词的"。
- 范围：Grok Imagine 视频（文生视频、图生视频、参考图生视频），重点看商品/服装/UGC 带货片。另外按新要求查了 GitHub 上的提示词仓库，结果见第 8 节。
- 本次没有生成任何视频，也没有改 SKILL.md。下面的"建议改动"只是提案，要等你同意才动。
- 对照对象：我们现在的技能 `/home/box/agent-data/workflows/tiktok-product-video/SKILL.md`，以及 12 月 8 日 7210 黑复刻实际发出的提示词 `replica_7210_black/seg*_send*.txt`。

---

## 0. 先说结论（8 条）

1. **我们的提示词太长，英文版还超过了 4096 字符的上限。** 7210 黑复刻实际发出的英文提示词有 7,791–8,588 字符，其中"Negative constraints"一段就占 1,267–1,503 字符。我们本地的 Grok 接入说明写着"提示词 1–4096 字符"，几个第三方指南也报 4096。我们用的 GenerateVideo 工具有没有截断，**还没核实**。中文版同样内容只要约 2,400–2,500 字符。
2. **Grok 基本不理会否定写法。** 一份实测报告写了 8 次"禁止溶解"，结果 9 个转场全是交叉溶解。我们 seg3 首版镜头 11→12 也出现了溶解。做法是改写成正向的"结束状态"，比如"片尾的景别和片头完全一样"。少数几句短否定看起来有效："no music"；没人说话时写两遍："she never opens her mouth to speak"。
3. **一次生成里要硬切多个镜头，不可靠。** 大家的共识是"一个提示词一个镜头"，需要切换就分开生成，再后期拼接。7210 复刻的 seg2 在 7 秒里排了 6 个镜头，最短一段只有 0.8 秒，出了臀部特写和深蹲变形。
4. **参考图：每张只给一个角色，写清楚"用它的什么、不用它的什么"。** 官方建议参考图多时每张一个角色、固定位置。跨段锁人物，多次调用之间最稳的是参考图模式（R2V）。用上一段的帧接着做图生视频（I2V）会逐段累积漂移。
5. **布料和服装细节是最容易被重画的部分。** 实测里人脸保留得最好，面料被重画。所以产品细节要按"部件"这一层来写（腰头、缝线、logo），动作要小，展示细节时用固定机位。
6. **真实感靠手机拍摄语言和瑕疵，不靠"高质量"这类词。** "flawless、porcelain、perfect、professional、cinematic"会被当成修图指令。要写成"朋友拿手机拍的"，加上手持轻微晃动、对焦呼吸、日常自动曝光，皮肤写可见毛孔。
7. **提示词的先后顺序就是时间顺序。** 写在前面的动作会先出现，放在最后的关键动作会迟到。时间戳能被读到，但人物的大动作会拖慢后面的节拍。
8. **GitHub 上专门讲 Grok 的仓库都不大（0–130 星）。** 最有用的方法反而来自 Seedance 的大仓库，比如 LearnPrompt/awesome-seedance 的"参考图：继承清单 + 不继承清单"。它还公开了把 240 条 Seedance 提示词放到 Grok Imagine 上重跑的结果，复现率 74%，说明这些方法大多能搬过来用。

---

## 1. 提示词长度与结构（短 vs 长、英文 vs 中文、顺序、时间戳、一次多镜头）

| 发现 | 来源 |
|---|---|
| 提示词上限 4096 字符（指南写"API-reported"）。 | https://github.com/thoxakihiko/grok-imagine-prompt-1.5-guide · https://github.com/Rion-Wu-tech/grok-video-workflow（"Grok prompts currently have a 4096 character limit"，还建议先把提示词压到 4096 以内再运行）· 本地 `/workspace/video-workflow/grok-editor-video-使用说明.md` 第 29 行 |
| 提示词会先被一个"改写（upsampler）LLM"重写，再送去生成。所以它是给改写器看的简报，不是直接给渲染器的指令。没写到的地方，模型会自己编（"Silence is a request for invention"）。 | https://docs.x.ai/developers/rest-api-reference/inference/videos （usage 字段：prompt-rewriting (upsampler) LLM）· https://prompt-architects.com/blog/156-how-to-prompt-grok-imagine-video-1-5 |
| 图生视频时图片已经带了构图、光线和风格，提示词只写"会发生什么变化"。如果把画面再描述一遍，等于给改写器留了跟原图争执的空间。 | https://github.com/thoxakihiko/grok-imagine-prompt-1.5-guide · https://prompt-architects.com/blog/156-how-to-prompt-grok-imagine-video-1-5 |
| 常见顺序：主体 → 动作 → 镜头 → 光线/风格 → 声音。一个镜头只放一个主体、一个动作、一个运镜。 | https://pixeldojo.ai/guides/xai-video-prompting-guide · https://www.fxi.studio/tutorials/grok-imagine-video-1-5 |
| 顺序规则："写在提示词开头的动作，会出现在片头"。埋在末尾的信息可能迟到。 | https://github.com/thoxakihiko/grok-imagine-prompt-1.5-guide |
| 时间戳：顺序会被遵守。切换镜头可能提前，人物做动作会按真人需要的时间来，后面的节拍跟着往后滑。 | https://justpictur.ing/guides/grok-imagine-video-1-5-prompting/ |
| 时间分段：每段 2–5 秒，每段只放一个主要动作；各段首尾相接，加起来等于总时长。没有音频输入时，纯文字的时间精度大约 0.5 秒。 | https://github.com/LearnPrompt/awesome-seedance/blob/main/docs/templates/en/timeline-shot-script.md |
| 一次生成多镜头：实测"8 条指令，零次硬切"，9 处转场都是交叉溶解。"One shot per prompt. If you need cuts, make separate clips and join them." | https://justpictur.ing/guides/grok-imagine-video-1-5-prompting/ · https://www.groksearcher.com/news/grok-imagine-video-1-5-prompts |
| 结尾：最后一段只放一个动作；收尾会变慢，所以要把最想停住的画面放在最后。 | https://justpictur.ing/guides/grok-imagine-video-1-5-prompting/ |
| 语言：Grok 广告技能写着"Default to English prompts for Grok generation"，用户用别的语言时再附他的语言做说明。flaqai 提供 15 种语言版本，说模型接受自然语言；口播原句要保留目标语言。**没有找到英文和中文提示词的对照实测。** | https://github.com/eliossor/grok-imagine-ads-video-skill · https://github.com/flaqai/awesome-grok-imagine |

**对照我们：** 我们的骨架有 11 段，包括"完整产品锁定""成年人物细节""生活场景""有来源的光线"这些长描述，最后再加一长串负面词。7210 复刻 seg2 v2 在 7 秒里有 6 个镜头（0–1.4、1.4–2.4、2.4–3.2、3.2–4.4、4.4–5.5、5.5–7 秒），每段都写了 hard cut，还专门加了"不要臀部特写"。首版出了臀部特写和深蹲变形。这和上面第 2、3 条一致。

---

## 2. 参考图 / 图生视频

| 发现 | 来源 |
|---|---|
| 提示词里按列表位置引用图片：`<IMAGE_0>`、`<IMAGE_1>`……如果同时设置了钉住的首帧 `image`，首帧占 `<IMAGE_0>`，参考图从 `<IMAGE_1>` 开始。 | https://docs.x.ai/developers/model-capabilities/video/reference-to-video |
| "With many references, give each one a single role and a fixed place in the scene, keep the cast small, and keep props static." | https://docs.x.ai/developers/model-capabilities/video/reference-to-video |
| 参考图生视频最高 720p；文生视频、图生视频原生 1080p。参考图模式**不锁首帧**。1.5 支持钉首帧、钉尾帧，以及最多 4 个中间关键帧（`keyframes`，在指定时刻经过那张图）。 | https://docs.x.ai/developers/model-capabilities/video/reference-to-video · https://docs.x.ai/developers/model-capabilities/video/image-to-video · GenerateVideo 工具说明（reference_image_paths 最多 14 张，keyframes 最多 4 个） |
| 跨多次生成锁人物，参考图模式（R2V）最强。I2V 接力是"conditioning, not pixel-copying"，每接一次都会漂一点，建议每 6–8 段用 R2V 重新锚定一次。会破坏一致性的做法：文生视频和 I2V/R2V 混用、中途改画幅、改动锚定图。 | https://github.com/pattalkslaw-del/grok-imagine-toolkit |
| 参考图要分成三部分写：① 给每张图一个固定标记；② 列出从它继承什么（脸型、肤色、发型、身材比例、每件衣服）；③ **另外列出不继承什么**（参考图的背景、姿势、构图、光线、文字）。只上传参考图不写锁定，模型会把它当风格参考。 | https://github.com/LearnPrompt/awesome-seedance/blob/main/docs/templates/en/character-reference-lock.md |
| 人物和产品分开锁。"Fewer, clearer references usually produce a more coherent brief than many redundant views." | https://github.com/flaqai/awesome-grok-imagine · https://github.com/LearnPrompt/awesome-seedance/blob/main/docs/templates/en/ugc-creator-review.md |
| 实测：第一帧几乎原样保留（35.5 dB），但"What gets repainted is fabric"。人脸 34.04 dB，服装面料 27.71 dB。建议服装细节写到"物件"这一层，别指望 2048 像素的刺绣在 720p 里完好保留。 | https://justpictur.ing/guides/grok-imagine-video-1-5-prompting/ |
| 图生视频不必重复源图的每个细节，只要重复最不能变的部分。 | https://github.com/flaqai/awesome-grok-imagine （中文提示词小贴士） |

**对照我们：** seg3 的绑定写得对：`<IMAGE_0>` 是人物，写明"只取脸、皮肤、头发、身材"；`<IMAGE_1>`、`<IMAGE_2>` 是裤子正背面，写明"只用于裤子，不复制图里模特的脸"。问题出在 seg1 的绑定里，把后腰 logo 写成了"tiny tone-on-tone dot logo"。产品库写明 logo 是**银白色反光烫印**（`/workspace/colorfulkoala/产品库/7210-7211_1730207819356213554/…md` 第 189 行）。提示词和参考图说法不一致时，改写器可能按文字改掉 logo。

---

## 3. 真实感：iPhone UGC 质感、自然的脸

| 发现 | 来源 |
|---|---|
| 真实手机感的写法："Filmed on a phone by a friend: handheld with small natural shakes, focus that breathes, everyday auto exposure, like a real social media video." | https://pixeldojo.ai/guides/xai-video-prompting-guide |
| "Ban the polish words. Flawless, porcelain, airbrushed, and perfect skin are instructions to remove you." "Perfect, flawless, professional, and high-end read as retouching." 对策：visible skin texture、no beauty filter；锁定句 "Keep my facial structure and natural skin tone unchanged." | https://www.aiportraitprompts.com/blog/grok-imagine-portrait-prompts/ |
| 用手机场景词（front camera、arm's length、mirror、window、car），比写镜头焦距有用。"Ask for an 85mm beauty campaign and a selfie in the same sentence and you get a smoothed face…" | 同上 |
| 靠相机瑕疵换真实感：手抖、对焦来回找、曝光呼吸、构图漂移。点名具体设备（"iPhone 16 Pro""mini DV"）。不要同时要"手持真实"和"4K 电影光"。脸不要占满画面，最近到胸口以上，因为大特写会暴露 AI 脸。 | https://github.com/LearnPrompt/awesome-seedance/blob/main/docs/templates/en/handheld-ugc-vlog.md |
| 官方示例里也有"skin pores. highly detailed faces."这类写皮肤细节的词。 | https://docs.x.ai/developers/model-capabilities/video/reference-to-video |
| 广告技能列出要避开的空泛形容词：cinematic、dynamic、premium、viral、beautiful；不要写 4K/8K 要求。 | https://github.com/eliossor/grok-imagine-ads-video-skill |

**对照我们：** 技能的真实感基线（iPhone 15、自然皮肤纹理、自动对焦曝光、手持微动、有来源光线）方向是对的，保留。7210 的提示词里还堆了不少否定修饰（"not AI video, not CGI, not a render""no skin smoothing or beauty filter"）。可以压成一句正向描述加 PixelDojo 那句手机拍摄语。

---

## 4. 负面提示词有没有用？怎么避免字幕、文字、水印

| 发现 | 来源 |
|---|---|
| "Negative prompts are ignored. Swap 'no crowds' for 'an empty street at dawn'." API 没有负面提示词参数。 | https://pixeldojo.ai/guides/xai-video-prompting-guide · https://prompt-architects.com/blog/156-how-to-prompt-grok-imagine-video-1-5 |
| 实测：写了 8 次禁止溶解，9 个转场全是交叉溶解。"The fix is never a ninth ban. It is to find the positive sentence that makes the [wanted result]…" | https://justpictur.ing/guides/grok-imagine-video-1-5-prompting/ |
| 要写"结束状态"，不要写"程度"。要"推进不超过 3%"，实际推进了约 20%；写成"the framing at ten seconds is identical to the framing at zero seconds"，首尾两帧逐像素一致。 | 同上 |
| 少数有效的短否定："No music"。"Ban speech twice if nobody speaks"：在声音段写一遍，再写成动作"she never opens her mouth to speak"。 | 同上 |
| "A short targeted negative ('no captions,' 'no music') works better than a long generic dump." | https://claid.ai/blog/article/grok-imagine-product-video-prompts |
| 不需要一大堆关键词。"Add a short `Avoid` sentence inside the main prompt that names the failures most likely for that shot." | https://github.com/flaqai/awesome-grok-imagine |
| 官方图片提示指南：避免清单太长容易被忽略；要说想要的样子（描述材质，而不是说"不亮"）。 | https://docs.x.ai/developers/model-capabilities/images/prompting-guide |
| 画面里的文字和图形会被重画：要文字就后期合成。生成的字体常出错，留干净的片尾帧，文字后期加。 | https://justpictur.ing/guides/grok-imagine-video-1-5-prompting/ · https://github.com/LearnPrompt/awesome-seedance/blob/main/docs/templates/en/ugc-creator-review.md |
| **水印：** Grok 官方 FAQ："Generated images and videos include a Grok watermark… There is no setting to remove the watermark."，并禁止去除。这条针对的是 grok.com 和 App。开发者文档里 11 月 7 日起的水印只覆盖文本模型输出，视频不在范围内。第三方说法互相矛盾。 | https://docs.x.ai/grok/faq · https://genativity.com/news/xai-grok-watermark-text-only-not-image-video |

**我们的成片：** 我抽了 12 月 8 日 7210 复刻的 seg1、seg2、seg3 和成片 v1 各 1 帧（第 3 秒），四帧都没看到 Grok 角标或别的水印（抽帧拼图在 `/workspace/video-workflow/research/wm/sheet.png`）。这说明我们这条生成通道目前没加水印，但每条交付前仍要检查，这是你 12 月 8 日定的规则。提示词里写"no watermark"管不住平台自己加的水印，只能靠出片后检查。

**对照我们：** 技能默认负面词有 30 多项，7210 的负面段有 1,267–1,503 字符。seg3 v2 为了禁止溶解，在镜头描述和负面段里反复写了 dissolve/crossfade/ghosting，首版还是出了溶解。

---

## 5. 口播 / 配音 / 口型

| 发现 | 来源 |
|---|---|
| 1.5 默认带音频，并对口型说话；`generate_audio=False` 出无声视频。可以用 `reference_audios` 选预设声音（最多 3 个），在提示词里写 `<AUDIO_0>`。 | https://docs.x.ai/developers/model-capabilities/video/reference-to-video · 工具说明 |
| 台词放在引号里，写明说话人和语气，句子要短。口型同步要求正脸、嘴在画面里、短句。 | https://pixeldojo.ai/guides/xai-video-prompting-guide · https://github.com/thoxakihiko/grok-imagine-prompt-1.5-guide |
| 每句口播控制在大约 8 个英文词以内；口型对不上时，缩短句子，而不是加"口型同步"之类的形容词。口播放在对应动作那一段里，不要单独列一块。写第一人称的感受，不写广告口号。 | https://github.com/LearnPrompt/awesome-seedance/blob/main/docs/templates/en/handheld-ugc-vlog.md · …/ugc-creator-review.md |
| 口播里的数字要拼写成单词（"number seven"）。同一次读法会在不同生成之间变化，建议生成 3–4 条挑一条。 | https://claid.ai/blog/article/grok-imagine-product-video-prompts |
| 广告技能：口播要短、正脸；可靠的广告文案放到字幕或后期。 | https://github.com/eliossor/grok-imagine-ads-video-skill |
| 官方产品广告示例的做法：口播另外用语音合成录好，再用 ffmpeg 叠到视频上，同时把视频原声压低。 | https://docs.x.ai/cookbook/examples/product-video-ad |
| 有用户反馈 Grok Imagine 会自己加多余对白；12 月初也有人反馈更新后出现眼部故障、口型坏掉。 | https://x.com/tappyai007/status/2127104807542612396 · https://x.com/grok/status/2128034352210612410 |

**对照我们：** 技能 2A 规定口播 3–4 句、每句不超过 12 个英文词。按上面的经验，每句可以再压到 8 个词左右，并把每句口播放进它对应的动作段。Grok 自己加对白的问题，用"写两遍不说话"来防。

---

## 6. 已知失败模式和修法（服装 / 产品广告）

| 失败 | 原因 / 修法 | 来源 |
|---|---|---|
| 镜头之间出现溶解，没有硬切 | 否定写法无效。改成一个镜头一段，后期拼接；或者设计明显的景别跳变，让模型不得不切（"You cannot ask for a cut. You can make one necessary."）。 | justpictur · groksearcher（链接同上）· 我们 7210 seg3 首版 |
| 布料纹理被重画、细节丢失 | 按部件写（腰头、缝线、logo），动作小；细节展示用固定机位、近景。 | https://justpictur.ing/guides/grok-imagine-video-1-5-prompting/ |
| 产品变形 | 减少产品本身的动作，改动镜头、光、反光、手或背景。"For product fidelity, animate light, reflections, particles, hands, or background more than the product body." | https://github.com/eliossor/grok-imagine-ads-video-skill |
| 衣服跟着身体变（瘦身、变色） | "衣服要适应模特原本身材，不要通过改变身体来适应衣服。"从头到脚逐件点名服装，并写明每个场景都一样。 | https://github.com/flaqai/awesome-grok-imagine （城市亚麻）· https://github.com/LearnPrompt/awesome-seedance/blob/main/docs/templates/en/fashion-lookbook.md |
| 每个节拍重复写服装，反而让外观变化 | 固定信息只在"固定块"写一次，再加一句全片锁定。 | https://github.com/LearnPrompt/awesome-seedance/blob/main/docs/templates/en/timeline-shot-script.md · seaimagine 中文版"参考图只描述一次外形" |
| 动作幅度被放大 | 有用户对比：要求堆得更高，Grok 把堆叠夸大了（"the pile got way bigger"）。写成结束状态。 | https://x.com/JimmyCarsttle/status/2128172347198697841 |
| 结果漂移 | "If output drifts: shorten the prompt and lock camera. If style changes: remove visual redescription." 每次只改一个变量，同一提示词多生成几条。 | https://github.com/eliossor/grok-imagine-ads-video-skill · https://claid.ai/blog/article/grok-imagine-product-video-prompts |
| 从背面拍成臀部特写、深蹲变形 | 我们 seg2 首版。说明里已经改成正侧面、前侧面拍。外部来源也建议避免极端特写。 | `replica_7210_black/03_出片记录.md` · LearnPrompt handheld-ugc 模板 |

---

## 7. 别人分享的示例提示词（原文引用）

**例 1 · 官方参考图模式，时装走秀**（https://docs.x.ai/developers/model-capabilities/video/reference-to-video）
> slow zoom in on the white fashion runway stage. then, the model from <IMAGE_0> walks in from the back of the shot from the white opening, and gracefully walk out onto the front of the white stage platform. they wear the shirt from <IMAGE_1> and black flared jeans. they look dramatically at the camera. high quality slow motion shot. fun, playful. skin pores. highly detailed faces. perfect shot. they reach the end of the runway and look at the camera as the camera slowly zooms. subtle smile.

可借鉴：用 `<IMAGE_n>` 分别绑定人物和衣服；用 "then" 串节拍；写 "skin pores"。里面的 "perfect shot" 属于容易导致塑料感的词，不借。

**例 2 · PixelDojo 手机真实感**（https://pixeldojo.ai/guides/xai-video-prompting-guide）
> A man in his thirties pours coffee into a mug in a small apartment kitchen, morning light from the window, steam rising. Filmed on a phone by a friend: handheld with small natural shakes, focus that breathes, everyday auto exposure, like a real social media video.

**例 3 · PixelDojo 对镜头口播**（同上）
> She looks into the lens with easy energy and says, warmly: "Okay, I did not expect this to actually work, but look at my skin." She turns the bottle to show the front, small laugh, loose handheld sway. Keep her exact face and the room from the photo.

**例 4 · flaqai 中文服装参考图（5 张参考图，10 秒，9:16）**（https://github.com/flaqai/awesome-grok-imagine ，`i18n/prompts.zh-CN.md`）
> 使用 <IMAGE_0> 的虚构成年模特身份、脸、肤色、发型、身高和真实身材；穿着 <IMAGE_1> 与 <IMAGE_2> 展示的同一套灰蓝色亚麻服装，并穿 <IMAGE_3> 的无品牌鞋；场景只使用 <IMAGE_4> 的混凝土城市连廊和下午侧光。衣服要适应模特原本身材，不要通过改变身体来适应衣服。
>
> 模特以自然步速向镜头走三步，镜头在胸口高度轻轻后退，始终保留完整身体和双脚。模特停下后侧转一次，展示衣服的侧面和背面，再回到四分之三正面姿势。亚麻衣摆、袖口和褶皱根据走路、转身和微风自然变化，纽扣、缝线、领口和裤长始终一致。最后一秒静止，便于查看版型。
>
> 声音：鞋底接触混凝土、轻微衣料摩擦、远处城市环境声。不要音乐、人声、字幕和快门声。
>
> 连续性锁定：人物身份与身材、服装正反结构、颜色、纽扣、缝线、鞋型、连廊几何和光线方向。
> 避免瘦身、增高、换脸、布料变色、鞋消失、多余配饰、Logo、镜子、夸张台步或镜头切换。

可借鉴：人物图和服装正背面图分开绑定，每张限定用途；"最后一秒静止，便于查看版型"。

**例 5 · flaqai UGC 护肤口播（参考图模式，10 秒）**（同上）
> Use the fictional adult creator's identity, face, natural skin, hair, and plain cream T-shirt from <IMAGE_0>. They hold the exact unbranded tube from <IMAGE_1> in a real bathroom with a slightly fogged mirror, folded towel, and ordinary shelf. Front-facing smartphone camera, arm's-length, minor natural framing drift, clear morning window light, no beauty filter.
>
> 0–2s: creator raises the tube beside their cheek so its design is visible and says, "Three weeks in — here's the honest update." 2–6s: they lower the tube, point once to a natural area of skin, and say, "Less tight after washing, but I still need moisturizer." 6–10s: they rotate the tube once, glance at it, then back to camera: "Good, not magic." Finish with a small shrug.
>
> Audio: close phone microphone, low extractor fan, one tube-cap click. No music or subtitles.

可借鉴：口播嵌在对应时间段里；手机前置、一臂距离；每个节拍一个动作加一句短口播。

**例 6 · Claid 上身服装细节（图生视频）**（https://claid.ai/blog/article/grok-imagine-product-video-prompts）
> One continuous medium shot, static camera, no cuts.
> A hand reaches in and gently tugs and smooths the chunky knit collar, the wool settles.
> Keep the model's face, the garment color, and the knit texture stable and true.
> No captions or scene changes
> Sound: a soft, cozy wool rustle as the collar is tugged. Quiet room tone. No dialogue. No music.

可借鉴：开头就写"One continuous shot, no cuts"；一个小动作；Sound 单独一行。

**例 7 · Cre8vid 参考图分角色**（https://www.cre8vid.com/grok-imagine-video-prompt-guide）
> Use Reference Image 1 for the woman's face, short black hair, and body proportions. Use Reference Image 2 only for the silver motorcycle jacket. Use Voice Reference 1 for her voice timbre. A rainy night street in Seoul, medium close-up, neon reflections moving across wet pavement. The woman steps beneath a shop awning, removes her helmet, and looks directly at camera while the camera slowly pushes in. She says in a low steady voice, "You took the long way." Her mouth matches the line. …

**例 8 · X 用户带时间戳的 10 秒图生视频对比**（https://x.com/JimmyCarsttle/status/2128172347198697841）
> 按 0-2s / 2-5s / 5-8s / 8-10s 分段，结尾写 "Natural skin texture, soft daylight, no text, no logos, no watermark."

---

## 8. GitHub 仓库（按对我们的有用程度排序）

星数是 2026-12-08 通过 GitHub 连接器查的；"最后提交"取 commits.atom，已换算成太平洋时间（PT）。

| # | 仓库 | 星 | 最后提交（PT） | 内容 | 可借鉴 |
|---|---|---|---|---|---|
| 1 | https://github.com/LearnPrompt/awesome-seedance | 2,802 | 2026-12-08 14:04 | Seedance 提示词库，1000+ 案例，27 个分类模板（时间线、参考图身份锁、手持 UGC、UGC 口播测评、时装 lookbook 等）。公开了跨模型重跑：Grok Imagine 240 次，复现率 74%。 | ① 参考图写"继承清单 + **不继承清单**"；② 人物和产品分开锁；③ 每段 2–5 秒、一个动作，段段相接；④ 用相机瑕疵换真实感，避免大特写脸；⑤ 口播每句约 8 词以内，放进动作段。Seedance 和 Grok 的差别：thoxakihiko 说 Seedance 能消化密集指令，Grok 更适合短提示。 |
| 2 | https://github.com/flaqai/awesome-grok-imagine | 4 | 2026-09-01 01:01 | Grok Imagine 1.5 提示词库：35 个英文配方，另有中文等 15 种语言版本；有服装参考图一致性片、UGC 护肤口播。 | 英文结构：MODE+OUTPUT / OPENING FRAME / ACTION+PHYSICS / CAMERA / AUDIO / CONTINUITY LOCK / AVOID；中文服装示例（例 4）；"短 Avoid 句代替关键词堆"；参考图"少而清楚"。 |
| 3 | https://github.com/thoxakihiko/grok-imagine-prompt-1.5-guide | 10 | 2026-09-27 10:55 | Grok Imagine 1.5 图片和视频提示指南：规格、顺序规则、Sound 段、口型规则、反模式。 | "图片承载构图光线风格，提示词只写变化"；顺序规则；4096 上限；口型：正脸、短句、写语气；一个片段一个动作。 |
| 4 | https://github.com/eliossor/grok-imagine-ads-video-skill | 0 | 2026-06-18 02:34 | Codex 技能：给 Grok Imagine 1.5 图生视频写广告提示词。 | "Default to English prompts for Grok generation"；漂移就缩短提示词并锁镜头；产品变形就减少产品动作，改动镜头和光；避开 cinematic/premium 等空词和 4K/8K。 |
| 5 | https://github.com/pattalkslaw-del/grok-imagine-toolkit | 5 | 2026-05-01 22:05 | Grok Imagine API 的 Python 客户端和参考文档，含角色一致性模式。 | 跨调用锁人物：R2V 最强；I2V 接力每 6–8 段用 R2V 重新锚定；不要混用文生视频和 I2V/R2V，不要中途改画幅。 |
| 6 | https://github.com/seaimagine/awesome-grok-imagine-1-5-prompts | 4 | 2026-08-31 23:11 | 70 个 Grok Imagine 1.5 视频提示词，有中文版和中文公式。 | 中文公式【格式】【主体锁定】【场景】【时间线】【镜头】【运动与物理】【声音】【连续性】【避免】，和我们的骨架接近；"参考图只描述一次外形"。 |
| 7 | https://github.com/Rion-Wu-tech/grok-video-workflow | 130 | 2026-05-31 08:49 | Grok 视频 API 生成、下载、抽帧审片的命令行工作流。 | 4096 上限；用联系表（contact sheet）抽帧检查动作连续、身份、手、文字、场景跳变。可以并入我们的交付前质检（包括水印检查）。 |
| 8 | https://github.com/dexhunter/seedance2-skill | 4,659 | 2026-09-19 11:18 | Seedance 2.0 提示词技能（中英双语）：@Image 参考语法、分时段提示、电商展示模板。 | @Image 角色分配表（首帧、人物、服装、产品、场景）；10 秒以上按时段写；常见错误：参考图没写用途、同一段里镜头指令矛盾、4–5 秒塞太多场景。 |
| 9 | https://github.com/imagineVid/awesome-grok-imagine-video-prompts-and-skills | 5 | 2026-12-08 15:05 | 24 个有来源和成片的 Grok 社区提示词，按镜头、口播、产品、连续性分类。 | 镜头简报模板：[时长+画幅][主体动作][场景] Camera / Beats / Audio / Preserve / Avoid；"先一个动作、一个镜头想法，再按需加"。产品案例多为电影感，离 UGC 较远。 |
| 10 | https://github.com/xigua0626/tiktok-ugc-seedance | 5 | 2026-06-01 20:51 | 把电商商品和 TikTok 对标视频转成 UGC 英文口播脚本和 Seedance 提示词。 | 四个强制确认门（卖点 → 对标拆解 → 脚本分镜 → 提示词），和你"先看提示词再生成"的规则一致；默认 iPhone 风格手机画面。 |
| 11 | https://github.com/guixingcheng11/ugc-womenswear-editor | 1 | 2026-08-05 01:04 | 美国女装 15 秒 UGC 剪辑方案：3 段 × 5 秒，美式英语口播加中文翻译，英文提示词在前、中文在后。 | "每个提示词块约 800 字符以内"；"保留手持微晃"；口播用缩写、口语化的美式英语。和我们的场景最接近，但星数很低。 |
| 12 | https://github.com/Alisa0808/vibe-creating-skill | 170 | 2026-06-17 02:12 | 双语视频提示词改写技能，支持 Grok Imagine 等模型。 | 删掉低价值的技术参数（焦段、曝光、调色），改写成它们的画面效果。但它自己说不适合逐字口型和严格分镜，所以只借"删参数"这一点。 |
| 13 | https://github.com/svenkatreddy/universal-video-skills | 20 | 2026-10-18 21:24 | 9 个通用视频技能：提示词、连续性、口播、拼接、模型适配、质检。 | 质检按镜头对照简报，并留帧证据；与模型无关的部分可参考。 |
| 14 | https://github.com/YouMind-OpenLab/awesome-grok-imagine-prompts | 63 | 2026-11-28 09:00 | 从 X 抓取的 3,459 条 Grok 提示词，多为奇幻、电影感。 | 有带时间戳的多分镜参考提示词，以及 "No on screen text, no captions, no logos, no watermarks."。对服装带货参考价值低。 |

排除：一批 apimart 等 API 中转站的推广仓库（60–133 星，名字里有 grok-video-prompts、grok-imagine-image-prompts 等，账号名是随机字符），内容重复，是导流用的，不算有用资料。

---

## 9. 对我们技能的建议改动

每条写明：保留 / 修改 / 新增，理由和来源。都只是提案，等你同意再改 SKILL.md。

1. **【修改】提交给 Grok 的提示词设长度上限：英文不超过约 3,500 字符，目标 1,200–2,500。**
   理由：7210 英文发送稿 7,791–8,588 字符，超过多处报告的 4096 上限；提示词越长，改写器越容易挑着执行。
   来源：本地 `grok-editor-video-使用说明.md`；https://github.com/Rion-Wu-tech/grok-video-workflow ；https://github.com/thoxakihiko/grok-imagine-prompt-1.5-guide ；https://prompt-architects.com/blog/156-how-to-prompt-grok-imagine-video-1-5
   待核实：我们的 GenerateVideo 工具说明里没写长度上限，需确认超长时是截断还是照常接受。

2. **【修改】长负面清单 → 一句正向"保持"句，加最多 2 句针对性短否定（"No music"、"Clean frame with no on-screen text, captions or stickers"）；没人说话时另写 "She never opens her mouth to speak"。**
   理由：否定写法基本被忽略（8 次禁溶解、0 次硬切），只有少数短否定有效。
   来源：https://justpictur.ing/guides/grok-imagine-video-1-5-prompting/ ；https://pixeldojo.ai/guides/xai-video-prompting-guide ；https://claid.ai/blog/article/grok-imagine-product-video-prompts ；https://github.com/flaqai/awesome-grok-imagine
   注意：你的无字幕、无贴纸规则不变，只是换一种写法去实现。产品防错项改写成正向的结束状态，例如"大腿正面从腰头到裤脚是一整块平整的黑色布面"。

3. **【修改】一次生成只做一个镜头。原来的"4 个镜头 hard cuts"改成每个镜头单独生成，后期拼接。**
   理由：Grok 的多镜头硬切不可靠；我们 seg3 首版出现溶解，seg2 7 秒塞了 6 个镜头后出问题。
   来源：https://www.groksearcher.com/news/grok-imagine-video-1-5-prompts ；https://justpictur.ing/guides/grok-imagine-video-1-5-prompting/ ；`03_出片记录.md`
   如果一定要在一段里换景，就设计明显的景别跳变（比如全身 → 腰部特写），或者用 1.5 的 `keyframes` 钉住关键时刻。

4. **【修改】时间戳改粗：每段 2–5 秒、只放一个主要动作，不写 0.1 秒精度；最后一段只放一个动作。**
   理由：纯文字时间精度约 0.5 秒；人物动作会拖慢后面的节拍；收尾会变慢。
   来源：https://github.com/LearnPrompt/awesome-seedance/blob/main/docs/templates/en/timeline-shot-script.md ；https://justpictur.ing/guides/grok-imagine-video-1-5-prompting/

5. **【修改】把最重要的动作和锁定放在提示词前部，顺序按时间线排。**
   理由：写在开头的动作先出现；埋在末尾的会迟到。我们现在把负面段放在最后，问题不大，但产品锁定被放在中后部。
   来源：https://github.com/thoxakihiko/grok-imagine-prompt-1.5-guide

6. **【修改】用首帧或上一段帧做图生视频时，不重写画面已有的人物、房间、光线，只写变化和最不能变的一两项。**
   理由：重写画面会给改写器留出和原图争执的空间；每个节拍重复写服装反而引起外观变化。
   来源：https://github.com/thoxakihiko/grok-imagine-prompt-1.5-guide ；https://prompt-architects.com/blog/156-how-to-prompt-grok-imagine-video-1-5 ；https://github.com/LearnPrompt/awesome-seedance/blob/main/docs/templates/en/timeline-shot-script.md
   技能第 138 行"在最终独立提示词中重复关键锁定"建议改成"锁定只写一次"。

7. **【新增】参考图绑定写成三部分：每张图的角色、用它的什么（继承清单）、不用它的什么（不继承清单：图里模特的脸、背景、姿势、光线）。人物和产品分开锁。**
   理由：只上传不写锁定，模型可能当风格参考；不写"不继承"，参考图的背景和姿势会被带进来。
   来源：https://docs.x.ai/developers/model-capabilities/video/reference-to-video ；https://github.com/LearnPrompt/awesome-seedance/blob/main/docs/templates/en/character-reference-lock.md ；https://github.com/flaqai/awesome-grok-imagine

8. **【新增】跨段锁人物：优先用同一张人物参考图走参考图模式（R2V）；用上一段帧接着做 I2V 时，每几段用人物参考图重新锚定一次。全程保持同一画幅，不混用文生视频。**
   理由：R2V 是跨调用锁人物最强的方式；I2V 接力会累积漂移。
   来源：https://github.com/pattalkslaw-del/grok-imagine-toolkit

9. **【新增】产品结构按"部件"正向描述，并和产品库逐项核对（logo 颜色、缝线、口袋）。细节镜头用固定机位、小动作。**
   理由：布料是最容易被重画的部分；7210 提示词把银白色反光 logo 写成了"tone-on-tone"。
   来源：https://justpictur.ing/guides/grok-imagine-video-1-5-prompting/ ；https://github.com/eliossor/grok-imagine-ads-video-skill ；产品库第 189 行

10. **【修改】真实感：加一句固定的手机拍摄语（"Filmed on a phone by a friend: slight natural handheld micro-shake, focus that breathes a little, ordinary auto exposure"），写"visible pores / natural skin texture"；删掉 cinematic、perfect、professional、8K 这类词；脸不要占满画面。**
    理由：修饰类词会被当成修图指令；大特写容易暴露 AI 脸。
    来源：https://pixeldojo.ai/guides/xai-video-prompting-guide ；https://www.aiportraitprompts.com/blog/grok-imagine-portrait-prompts/ ；https://github.com/LearnPrompt/awesome-seedance/blob/main/docs/templates/en/handheld-ugc-vlog.md

11. **【修改】口播：每句压到约 8 个英文词以内，放进对应动作段，用引号写原句，写明语气；正脸、嘴在画面里。**
    理由：长句会让口型变差；口播和动作分开写容易错位。
    来源：https://github.com/thoxakihiko/grok-imagine-prompt-1.5-guide ；https://github.com/LearnPrompt/awesome-seedance/blob/main/docs/templates/en/ugc-creator-review.md
    备选：如果 Grok 口播不稳定，可以像官方示例那样把口播另外合成，后期叠上。来源：https://docs.x.ai/cookbook/examples/product-video-ad

12. **【修改】提示词语言：建议做一个小对照测试。同一个镜头分别用英文短稿和中文短稿各生成 1–2 条，看哪个更稳。**
    在测试之前，交付给你看的提示词仍然附中文对照，方便你审。
    理由：有 Grok 广告技能主张默认英文；中文库也提供中文提示词；没找到对照实测。你的技能现在是"最终生成提示词默认中文"，所以要先测再定。
    来源：https://github.com/eliossor/grok-imagine-ads-video-skill ；https://github.com/flaqai/awesome-grok-imagine

13. **【新增】提交前做一次"提示词自检"：字符数；镜头数（是否只有一个）；有没有长否定清单；参考图有没有逐张写用途；产品事实有没有和产品库冲突；有没有修饰类词。**
    来源：综合以上；字符数参考 https://github.com/Rion-Wu-tech/grok-video-workflow

14. **【新增】出片后抽帧检查：用联系表看身份、产品结构、手、文字、水印、溶解。**
    理由：你 12 月 8 日要求交付的视频不能有任何水印。官方 FAQ 说 grok.com/App 的生成内容带 Grok 水印；我们 12 月 8 日的成片抽帧没看到。
    来源：https://github.com/Rion-Wu-tech/grok-video-workflow ；https://docs.x.ai/grok/faq

15. **【保留】产品合同、一个主画面证明、口播结构（点名人群 → 可核对事实 → 口播购物车引导）、成片无字幕贴纸、生成前先给你看提示词等你同意、真实感基线、质检门。**
    理由：这些和外部经验不冲突，而且来自你的规则和同行数据。

### 示例：按上面建议缩短的 seg1 草稿（没有生成，只给你看写法）

英文草稿 1,443 字符，原 seg1 发送稿 8,408 字符。文件：`/workspace/video-workflow/research/draft_seg1_short_en.txt`

```text
Reference images: <IMAGE_0> = the woman (use only her face, skin, hair and body); <IMAGE_1> = front view of the black 7210 leggings; <IMAGE_2> = back view of the same leggings, with the small round silver-white reflective logo at the center of the back waistband. Use <IMAGE_1> and <IMAGE_2> only for the leggings, not for the models in them.

Vertical 9:16 phone video filmed by a friend holding an iPhone: slight natural handheld micro-shake, focus that breathes a little, ordinary auto exposure. Real natural skin with visible pores and small imperfections.

One continuous shot, no cut. Full-body medium shot, head to feet in frame. The woman from <IMAGE_0> stands in profile, turns to face the camera and shifts her weight onto one foot; one hand rests lightly on the outside of her hip. The framing at the end is the same full-body shot as at the start.

Leggings: pure black matte 7210 as in <IMAGE_1> and <IMAGE_2>. The front of the thighs is one smooth black panel from the wide high waistband to the hem just above the ankle. The wide single-layer waistband has one horizontal stitch line along its lower edge.

Light: window light from the left, soft real shadows on her right side.

Sound: quiet room tone and soft fabric rustle. No music. She never opens her mouth to speak.

Keep throughout: her exact face and body, the black leggings, the room and the light direction. Clean frame with no on-screen text, captions or stickers.
```

中文对照：
```text
参考图：<IMAGE_0> = 人物（只取她的脸、皮肤、头发、身材）；<IMAGE_1> = 黑色 7210 正面；<IMAGE_2> = 同一条裤子背面，后腰中间有一个银白色反光小圆 logo。<IMAGE_1>、<IMAGE_2> 只用于裤子，不取图里模特的样子。

竖屏 9:16，朋友拿 iPhone 拍的手机视频：轻微自然手持晃动，对焦有一点呼吸感，日常自动曝光。真实自然的皮肤，可见毛孔和小瑕疵。

一镜到底，不切换。全身中景，从头到脚在画面内。<IMAGE_0> 的女生侧身站着，转身面向镜头，重心移到一只脚上，一只手轻轻放在同侧胯外侧。结尾的景别和开头一样是全身。

裤子：和 <IMAGE_1>、<IMAGE_2> 一样的纯黑哑光 7210。大腿正面从宽高腰头到脚踝上方的裤脚，是一整块平整的黑色布面。宽单层腰头下沿有一道横向缝线。

光线：左侧窗光，她右侧有柔和真实的阴影。

声音：安静的房间底噪和轻微布料摩擦声。没有音乐。她始终不开口说话。

全程保持：她原本的脸和身材、黑色裤子、房间和光线方向。画面干净，没有屏幕文字、字幕或贴纸。
```

和原 seg1 的区别：去掉 4 个镜头的硬切，改成一镜到底；删掉 1,267 字符的负面段；删掉身高体重尺码这类内部选角信息；logo 改成产品库里的银白色反光。背面 logo 如果要展示，单独做一个背面镜头。

---

## 10. 还没核实的点

- 我们的 GenerateVideo 工具对超过 4096 字符的提示词是截断、报错，还是照常接受。
- 英文和中文短提示词在 Grok 上哪个更稳，没有对照实测。
- 平台水印：官方 FAQ 针对 grok.com/App；我们这条生成通道的成片抽帧没看到水印，但只抽了 4 帧。

## 附：主要来源

- 官方：https://docs.x.ai/developers/model-capabilities/video/reference-to-video · https://docs.x.ai/developers/model-capabilities/video/image-to-video · https://docs.x.ai/developers/rest-api-reference/inference/videos · https://docs.x.ai/developers/model-capabilities/images/prompting-guide · https://docs.x.ai/cookbook/examples/product-video-ad · https://docs.x.ai/grok/faq
- 指南：https://pixeldojo.ai/guides/xai-video-prompting-guide · https://justpictur.ing/guides/grok-imagine-video-1-5-prompting/ · https://prompt-architects.com/blog/156-how-to-prompt-grok-imagine-video-1-5 · https://claid.ai/blog/article/grok-imagine-product-video-prompts · https://www.cre8vid.com/grok-imagine-video-prompt-guide · https://www.fxi.studio/tutorials/grok-imagine-video-1-5 · https://www.groksearcher.com/news/grok-imagine-video-1-5-prompts · https://www.aiportraitprompts.com/blog/grok-imagine-portrait-prompts/
- GitHub：见第 8 节
- X：https://x.com/JimmyCarsttle/status/2128172347198697841 · https://x.com/tappyai007/status/2127104807542612396 · https://x.com/grok/status/2128034352210612410
- 本地资料下载在 `/workspace/video-workflow/research/src/`
