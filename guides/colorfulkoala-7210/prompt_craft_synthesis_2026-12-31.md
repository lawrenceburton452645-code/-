# 7210 视频提示词复盘与升级总结（2026-12-31）

本总结对照了全部已沉淀参考资料：
- GitHub 真实感指南：`guides/ai-video-realism/README.md`
- Atelier-Canvas 开源方法论：`/workspace/video-workflow/atelier_canvas_distilled.md` 与 `/workspace/atelier-notes/shoppable_skills.txt`
- 12 月美区 300k+ 爆款拉片：`/workspace/cloud-library/tiktok-us-womens-apparel/2026-12/ANALYSIS.md`
- Grok 1.5 提示词调研：`/workspace/video-workflow/research/grok_prompt_research_2026-12-08.md`
- 近期实发提示词对比：`7210_1230_grok/` vs `7210_1231_grok/`

---

## 一、诊断出的 5 个核心拖后腿问题

1. **缺失手机实拍光学物理参数，导致模型自动退回“AI 电影广告感”**
   - 12/31 两版只泛泛写了 `handheld smartphone video`，未写入 `guides/ai-video-realism` 的核心去 AI 感参数（`30fps (not 24)`、`smart HDR flat tone with lifted shadows`、`neutral white balance`、`deep focus, no bokeh`、`not cinematic, no color grade`、`digital stabilization micro-jitter`、`AF/AE breathing`、`~24mm phone lens held at chest-to-eye height`），导致成片容易出现浅景深虚化、电影调色和棚拍蜡感。
2. **黄昏/蓝调混合光压暗黑裤细节并诱发塑料肤感**
   - 12/31 v1 用了 `dusk, golden hour fading into blue hour` + 停车场路灯，正踩中真实感指南的避坑点（`not golden-hour light`）。黑裤在暗部与混合暖冷光下容易发糊发灰，人物肤色也更容易发橘发僵。
3. **美式场景过于空泛像渲染空镜，缺少“有生活痕迹的叙事细节（lived-in narrative clutter）”**
   - 12/31 仅写“成排 SUV、远景模糊商超”，缺少真实美国日常锚点（如美式公寓地毯、白色踢脚线、推拉镜门衣柜、未完全铺平的灰色被子、台面充电线与保温杯；或美式郊区木板外墙住宅、白色车库门、水泥车道与草坪灌木）。
4. **开头过度堆砌重复的负面/规则套话，挤占了画面与物理动作预算**
   - 12/31 v1 开头两段把 `strictly real-time normal everyday speed` 重复写了两遍，并在各镜反复复读约束；按 Grok 1.5 调研原则，**核心锁定写一次写透即可，把 3,500–3,890 字符预算花在具体空间纵深、光线方向、面料受力褶皱与动作起止衔接上**。
5. **人物微动态与四镜叙事连续性不足**
   - 人物缺少自然碎发、真实眨眼/眼动等“活人微动态”；四镜动作偏“走两步→转身→深蹲”的孤立目录摆拍，缺少“上一镜完成态自然承接下一镜起始态”的一气呵成生活叙事流。

---

## 二、本轮落地的 6 项具体升级

1. **硬注入 iPhone 实拍光学锁**：`shot on iPhone, 30fps (not 24), smart HDR flat tone with lifted shadows, neutral white balance, deep focus, no bokeh, not cinematic, no color grade, slight handheld digital stabilization micro-jitter, natural AF/AE breathing, 24mm phone camera held at chest-to-eye height`。
2. **全面改用高还原明亮自然光**：室内用柔和室内平光 + 画面外自然窗光（镜头不拍窗户）；户外用干净明亮的阴天/日间漫射光（`bright neutral overcast daylight`），确保哑光黑裤轮廓清晰、阴影不死黑、肤色清爽自然。
3. **补足美式真实生活锚点（Lived-in American Context）**：第一条落地美式公寓卧室 + 推拉镜门衣柜；第二条落地美式郊区住宅水泥车道 + 打开的 SUV 后备箱。
4. **升级活人微动态（同时严守 7210 零坑洼红线）**：加入几根自然碎发（`a few loose flyaway strands`）、单侧别耳后、自然眼动与轻眨眼（`natural eye movement, quick natural blinks, candid unposed energy`），彻底避开 `pores / uneven / skin texture / dappled / smooth / relaxed / gently` 等禁用词。
5. **强化 Atelier-Canvas 每镜五要素与跨镜连续动作链**：每镜明确写清「起始姿态 → 过程 → 完成态」、左右手各自持物/位置、单一运镜与重心落地，让 4 个整帧硬切镜头拼成一条真实连贯的 15 秒生活故事。
6. **去重压缩规则样板，释放细节密度**：参考图绑定、腿侧纯黑无竖线视觉锁、整帧硬切无残影锁各写一次并保持精准完整，把字数精准落在 **3,550–3,880 字符**（严格 < 4,096）且禁用词 0 命中。

---

## 三、后续可同步到 `colorfulkoala-grok-video-model-fit` 的小优化

- 在第 3 节「光影、曝光与场景氛围」补充：明确优先干净日间漫射光/中性室内平光，避免黄昏蓝调/金色夕阳强暖光压暗纯黑瑜伽裤。
- 新增 iPhone 30fps / Smart HDR / Deep Focus / No Bokeh / No Color Grade 标准光学句段，与现有无坑洼肤质规则兼容并存。
- 强调每项锁定句全文精准写一次，避免重复复读挤占动作与环境细节。
