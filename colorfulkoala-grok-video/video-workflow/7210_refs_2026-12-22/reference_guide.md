# 7210 黑色参考资料整理（2026-12-22）

用途：回应 12-21 的反馈——①人物（尤其面部）AI 感重、整体也有点；②不露脸可以作为一个方向，但不要全改；③侧面又出现缝线；④Logo 图案别搞错。
本文件只整理参考图和资料，**没有生成任何视频**。

---

## 一、本地 7210 参考图（已逐张看过）

来源目录：`/workspace/colorfulkoala/产品库/7210-7211_1730207819356213554/`

### 1. 侧面：大腿外侧无缝

| 文件 | 说明 |
|---|---|
| `/workspace/video-workflow/7210_refs_2026-12-22/7210_black_side_view_08.jpg` | **首选**。黑色官图 08.jpg 原图（1979×2560），纯侧面全身，清晰锐利 |
| `/workspace/video-workflow/7210_refs_2026-12-22/7210_black_side_view_08_crop.jpg` | 同上，裁掉两侧多余白边 |
| `/workspace/video-workflow/7210_refs_2026-12-22/7210_black_side_waist_hip_outer_thigh_08_crop.jpg` | 腰头 + 胯 + 大腿外侧局部放大，用来核对侧面缝线 |

看到的情况：
- 从腰头下沿往下，胯侧、大腿外侧、小腿外侧是**一整片连续的黑色哑光面料**，没有竖向缝线，也没有口袋。
- 侧面能看到的缝线只有两处，都**只在腰头上**：①腰头侧边有一条很短的竖缝，从腰头顶边往下，到腰头下沿那条横缝就结束了，没有延伸到胯和大腿；②腰头下沿有一条绕腰一圈的横缝。
- 所以交付前查版型时：**腰头侧面那一小段竖缝是真实存在的，不算错；错的是胯以下大腿外侧出现竖缝或口袋轮廓。**
- 注意：08.jpg 里模特一只手放在大腿外侧前面。给模型当参考图没问题，但写提示词时不要设计“手摸/轻点大腿外侧”的动作（沿用 12-18 的规则）。
- 备选侧面：`images/25_desc.webp` 左半是黑色侧面全身，但只有 800×407，分辨率低，不如 08.jpg。`images/black_official/09.jpg` 是侧前方，能看到大腿内侧缝线。

实拍视频检查结果：`实拍视频/7210-real-shot.mp4`（约 38 秒）是灰褐色样品**平放在地上**、手持俯拍、手指指认细节，**没有上身，也没有侧面穿着画面**，所以截不出可用的侧面穿着帧。官图 08.jpg 已经清楚，不需要从实拍里截帧。

### 2. 后腰考拉 Logo

| 文件 | 说明 |
|---|---|
| `/workspace/video-workflow/7210_refs_2026-12-22/7210_logo_upright_official.png` | **正方向标准图（首选）**。用户提供的正方向高清 Logo 特写，以此为准 |
| `/workspace/video-workflow/7210_refs_2026-12-22/7210_logo_pattern_closeup_from_realshot.jpg` | 实拍 frame_35s.jpg 裁出（注意原视频平放横拍，旋转了 90 度，仅供对照，方向以上面正方向标准图为准） |
| `/workspace/video-workflow/7210_refs_2026-12-22/7210_realshot_back_logo_frame35s.jpg` | 实拍 frame_35s.jpg 原帧 |
| `/workspace/video-workflow/7210_refs_2026-12-22/7210_black_back_view_06.jpg` | 黑色官图 06.jpg 背面全身，看 Logo 位置和后腰 V 形育克 |
| `/workspace/video-workflow/7210_refs_2026-12-22/7210_black_back_waistband_logo_06_crop.jpg` | 黑色后腰局部：Logo + V 形育克缝线 + 后中缝 |
| `/workspace/video-workflow/7210_refs_2026-12-22/7210_logo_pattern_closeup_from_blue_ink_06gallery.jpg` | 墨蓝色轮播图 06_gallery.webp 的 Logo 放大，图案与实拍一致（图是斜的） |

Logo 的准确样子（按用户提供的正方向标准图 `7210_logo_upright_official.png`）：
- **外形**：一个小圆，底色是银白/浅灰白，带反光质感。
- **圆内镂空线条（正方向）**：
  - 中间一条**竖直粗线**贯穿上下，两端圆头；
  - 竖线**左侧**是一道向左弯出的 **C 形弧线**，弧线上下两端接到竖线上；
  - 竖线**左上角**（C 形弧线上方、竖线左侧）有一个**小圆点/竖椭圆点**；
  - 竖线**右侧**上下各伸出一条**横向短线**（一上一下两条横杠，右端圆头）。
- 整体是简化的几何图形（类似 CK 变形/抱树干的极简考拉抽象标），**方向必须是竖线居中、C 弧在左、两横杠在右、小圆点在左上**；不要画歪 90 度，也不要画成普通英文字母或写实考拉。
- **位置**：只在背面，后腰宽腰头的上半部分，左右居中，位于后腰 V 形（弧形）育克缝线尖点的正上方。正面腰头没有 Logo。
- **颜色**：实拍样品上是银白色反光。黑色官图 06.jpg 上，Logo 是比面料略浅的深灰色（低调的同色系反光），不是亮白。两种都对，取决于光线和颜色；核对重点是**图案形状和位置**，不要画成别的图形、字母或品牌标。

### 3. 和昨天（12-21）那批的关系
12-21 升级样片和引流视频的提示词里，3 张参考图分别是正面、背面、正面腰头特写，**没有侧面图**；文字里虽然写了外侧无缝，但模型在侧身镜头里仍然画出了侧缝。下一步如果要做，可以把侧面 08.jpg 作为参考图之一。

---

## 二、降低 AI 感（面部 + 整体）

### 原因（资料里的共识）
- AI 人物显假，主要是皮肤：模型把脸磨得过平、去掉毛孔、光线四面均匀，看起来像娃娃或精修图。其次是模特级的对称五官、背景太干净、镜头太稳。（[Arcads](https://www.arcads.ai/blog/make-ai-skin-look-real)）
- 图像模型在后期训练里偏向“好看”，所以提示词里写 beautiful / flawless / perfect skin / stunning / 8k / masterpiece，反而会加重塑料皮肤。（[Grok Imagine 博客：fix plastic skin](https://grokimagineapp.com/blog/fix-ai-plastic-skin)）
- 塑料皮肤的五个迹象：没有毛孔、肤色一片均匀、下颌和脖子边缘发亮、嘴唇像涂了油、头发成块没有碎发。（同上）

### 可执行做法
1. **去掉“好看/精修”类形容词**：不写 beautiful、gorgeous、stunning、flawless、perfect skin、glowing、radiant、photogenic、8k、masterpiece。12-21 的提示词里有 “naturally attractive … photogenic … radiant natural skin”，这类词容易把脸推向 AI 网红脸。改成写普通人、具体年龄、具体肤质。
2. **写真实皮肤细节**：“natural skin with visible pores, slight uneven skin tone, a few flyaway hairs”，有淡妆就写 light makeup。（[Grok Imagine 博客](https://grokimagineapp.com/blog/fix-ai-plastic-skin)、[Solo Ad Lab](https://soloadlab.com/playbooks/believable-ugc-precision-prompting/)）
3. **光线写成真实的日常光**：写清光源和方向，比如 “daylight from a window on the left, slightly uneven exposure”，允许额头有一点过曝；不要棚拍光、环形灯、四面柔光。（[Medium：The one prompt that makes AI UGC ads stop looking plastic](https://mateostarcevicfilipovic.medium.com/the-one-prompt-that-makes-ai-ugc-ads-stop-looking-plastic-copy-it-below-55b0a4fccdc3)、[Solo Ad Lab](https://soloadlab.com/playbooks/believable-ugc-precision-prompting/)）
4. **镜头写成手机实拍的样子**：“filmed on a phone by a friend: handheld with small natural shakes, focus that breathes, everyday auto exposure”，构图略偏、人物不完全居中。（[PixelDojo：Grok 视频提示指南](https://pixeldojo.ai/guides/xai-video-prompting-guide)、[Medium](https://mateostarcevicfilipovic.medium.com/the-one-prompt-that-makes-ai-ugc-ads-stop-looking-plastic-copy-it-below-55b0a4fccdc3)）
5. **背景要有生活痕迹**：普通房间里放两三件日常物品（杯子、植物、搭在椅子上的衣服），不要空房间、样板间。（[Solo Ad Lab](https://soloadlab.com/playbooks/believable-ugc-precision-prompting/)）
6. **动作和表情不要摆拍**：从动作中间开始拍，保留自然的小动作、眨眼、视线移动；不要一直保持标准微笑、面对镜头摆姿势。（[fal：UGC realism prompting guide](https://fal.ai/learn/tools/meta-muse-video-2-ugc-realism-prompting-guide)、[Arcads](https://www.arcads.ai/blog/make-ai-skin-look-real)）
7. **减少正脸大特写**：正脸近景是 AI 最容易露馅的地方。可以用中远景全身、半侧脸、回头一瞬，或者不露脸的构图（见第三部分），但不全部改成不露脸。
8. **先定真实感首帧，再图生视频（可选测试方向）**：先做一张像手机实拍的首帧图，把皮肤和光线调对，再让它动起来；图生视频会沿用首帧的脸和质感。xAI 文档说明：只传 `image` 就是图生视频，模型按这张图做动画；也可以把这张图固定为首帧，同时传参考图。（[xAI：Image-to-video](https://x.ai/docs/developers/model-capabilities/video/image-to-video)、[xAI：Reference-to-video](https://x.ai/docs/developers/model-capabilities/video/reference-to-video)、[Arcads](https://www.arcads.ai/blog/make-ai-skin-look-real)）
   - 风险：首帧如果是棚拍官图风格，成片也会带棚拍感，所以首帧本身要是手机随手拍的质感。
9. **参考图分工写清楚**：xAI 文档说，参考图用来引入特定的人、物品、服装，但**不会锁定首帧**；提示词里用 `<IMAGE_0>`、`<IMAGE_1>` 按顺序指代参考图。可以把侧面图单独指定为“版型参考”，避免模型拿正面图去猜侧面。（[xAI：Reference-to-video](https://x.ai/docs/developers/model-capabilities/video/reference-to-video)）
10. **一次只改一个变量**，方便看出哪一项起作用。（[Medium](https://mateostarcevicfilipovic.medium.com/the-one-prompt-that-makes-ai-ugc-ads-stop-looking-plastic-copy-it-below-55b0a4fccdc3)）

提示词里可直接用的真实感描述（英文，来自上面资料，按我们的规则去掉了否定式产品描述）：
```
filmed on a phone by a friend, handheld with small natural shakes, everyday auto exposure
natural daylight from a window on one side, slightly uneven exposure
natural skin texture with visible pores, slight uneven skin tone, a few flyaway hairs
ordinary lived-in room with a couple of everyday objects
caught mid-movement, relaxed natural expression
```

---

## 三、TikTok 瑜伽裤拍法与开头参考

### 1. 不露脸拍法（作为一个方向，不全改）
- **数据参考**：Virlo 统计了 2026-10-01 至 11-05 发布的 TikTok 和 Instagram 视频。TikTok 上不露脸视频的播放量是同类视频的 1.07 倍，露脸的是 0.95 倍；**时尚类**不露脸 1.32 倍，露脸 1.01 倍；健身类不露脸 1.12 倍，露脸 0.93 倍。其中“无声不露脸（画面+音乐+一行字）”在时尚类里表现最好。这是第三方统计，只作方向参考。（[Virlo：Faceless content](https://virlo.ai/data/faceless-content)）
- **对镜手机挡脸**：全身镜前举手机拍，手机挡住脸。注意手机不要挡住腰和腿，否则看不到裤子；资料也提醒镜子自拍时手机容易挡住部分衣服，可以稍微往旁边拿一点。（[Obvious Magazine：outfit video](https://www.obviousmag.com/why-every-personal-style-account-is-starting-to-look-like-a-mini-fashion-show/)）
- **脖子/锁骨以下取景**：画面从锁骨或腰往下到脚踝，做转身、提腰、走动。好处是焦点全在腰腹、臀腿线条和面料上，也避开了面部 AI 感。
- **背影走路 / 背影回头前停住**：出门、拿咖啡、走廊里往前走，镜头跟在后面拍背影，展示后腰 V 形育克和臀部线条。
- **动作测试**：走路、转身、坐下、深蹲，看裤子贴合和是否透光。CartViral 把“on-body in motion（walk, turn, sit）”和“movement: walk, sit, squat”列为服装类该拍的内容。（[CartViral：fashion playbook](https://cartviral.com/tiktok-playbooks/fashion)）
- **面料动态开头**：CartViral 的开头模板里有 “The way this [fabric] moves”，首帧是慢动作拍面料垂坠或摆动，不需要露脸。（同上）
- **镜前半转身**：CartViral 的 “This is your sign to …” 模板，首帧是全身镜前半转身的穿搭检查。（同上）

### 2. 露脸但自然的手机实拍风格
- **像朋友随手拍**：手机手持、轻微晃动，普通日光，人物在做事情而不是对着镜头摆拍。（[PixelDojo](https://pixeldojo.ai/guides/xai-video-prompting-guide)、[fal](https://fal.ai/learn/tools/meta-muse-video-2-ugc-realism-prompting-guide)）
- **说话说到一半的瞬间**：嘴半张、正在说话的样子，比摆好的微笑更像真人。（[Solo Ad Lab](https://soloadlab.com/playbooks/believable-ugc-precision-prompting/)）
- **真实的人讲真实的使用感受**：Halara 全球品牌总裁在 Forbes 采访中说，TikTok 上能火靠的是内容真实、有共鸣；她看好“讲清楚东西在真实生活里怎么用”的创作者。（[Forbes：Halara](https://www.forbes.com/sites/sboyd/2024/02/29/how-activewear-brand-halara-harnessed-the-marketing-power-of-tiktok/)）
- **功能先行的试穿**：Motion 整理的 Halara 广告里，常见做法是真人在家里展示具体的版型效果（收腹、提臀、遮小腹），转身看背面，风格是随手拍的 UGC。（[Motion：Halara Leggings](https://motionapp.com/library/halara-leggings)，这是 Meta 广告库，不是 TikTok 数据）
- **运动品牌常见形式**：lululemon、Gymshark 的创作者视频常见“一条裤子多种穿法”“新装备第一次训练”“镜前换装转场”，手机拍摄，开头几秒就让产品动起来。（[Sprites：lululemon UGC examples](https://www.sprites.ai/lululemon-ugc-examples)）

### 3. 构图和镜头位置（露脸、不露脸都适用）
- 手机竖屏，镜头在胸口到腰的高度，离人大约 5–8 英尺，头和鞋都在画面里。（[Obvious Magazine](https://www.obviousmag.com/why-every-personal-style-account-is-starting-to-look-like-a-mini-fashion-show/)、[Viryze](https://viryze.com/blog/film-fashion-content-tiktok)）
- 全身穿搭视频的基本动作：走向镜头、转身、停一下、再走。（[Obvious Magazine](https://www.obviousmag.com/why-every-personal-style-account-is-starting-to-look-like-a-mini-fashion-show/)）
- 一直正面朝镜头会看不到背面和侧面的剪裁，要加一个半转身。（同上）
- 只用窗光，关掉顶灯，避免两种色温混在一起。（同上）

### 4. 近期服装类热门形式（参考，不一定适合 7210）
Volume 在 2026-12-21 统计的服装类热门形式里，排前面的有：“只换一件，其余不变”（同一机位、同一姿势，只换一件单品）、“先拍改造前，再揭晓改造后”。可以借鉴“同一机位对比”的思路，但要注意不挂车、不加屏幕文字的规则。（[Volume：fashion this week](https://tryvolume.app/working/fashion)）

---

## 四、仍然有效的规则（提醒）
- 交付视频里不加字幕、贴纸、屏幕文字、水印；字幕由 Jinlong 后期自己加。
- 7210 大腿外侧是一整片光滑面料，缝线只在大腿内侧；提示词正向描述，不写 “no side pockets”，不设计摸大腿外侧的动作。
- Mac 的日期视频文件夹里只放 mp4。
- 发布 AI 视频时提醒打开 AIGC 标识。TikTok Shop 美国站的 AI 内容规定见：[TikTok Shop University](https://seller-us.tiktok.com/university/essay?knowledge_id=491489038501663&lang=en)
- 用户说了“先别做视频”，这批资料只供参考，等他确认后再做。

## 五、链接核对（2026-12-22）
- 上面引用的链接都打开读过内容。curl 检查时 Medium 和 Forbes 返回 403（网站拦截脚本访问），但网页抓取工具成功读到了正文，不是失效链接。
- TikTok 的 discover 页面（例如对镜手机挡脸的话题页）只能拿到空壳页面，看不到具体视频，所以没有引用。
