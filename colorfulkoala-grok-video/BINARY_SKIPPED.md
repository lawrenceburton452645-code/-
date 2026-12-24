# 图片 / 视频未能上传说明

GitHub 连接器的 `push_files` / `create_or_update_file` 只接受文本内容，服务端会把 `content` 按 UTF-8 文本再做 base64 编码后写入，因此**无法把原始图片字节原样写入**（会被拒绝或损坏）。2026-12-11 和 2026-12-24 两次都没有上传任何图片、视频、音频。

未上传的二进制包括（本地仍在）：

- `colorfulkoala/产品库/**/images/` 产品图（jpg/webp/png）
- `colorfulkoala/产品库/**/实拍视频/*.mp4`
- `素材库/7210/` 全部用户素材图（含 `logo位置_用户标注.png`）
- `video-workflow/7210_refs_2026-12-22/` 9 张已核验的 7210 参考图（背面 06、侧面 08、正方向 Logo 标准图及局部裁剪/Logo 特写），以及 `_review/` 下的核对图
- `同行爆款/videos/`、`爆款拆解/**/videos/` 及抽帧对比图
- Instagram 复刻过程中的 `.mp4` 片段
- 音频 `.wav` / `.mp3`

如需把图片和视频也放进 GitHub，请在电脑上用 `git` 或 GitHub Desktop 直接推送二进制，或在 GitHub 网页上用 Upload files 上传。

## 其他未收录

- Chalovelo 产品与技能（按要求排除）
- `入职计划_2026-12.md`（入职计划，不是视频技能资料）
- `产品库/_raw/orders.pkl`（含买家昵称、电话、地址等个人信息，禁止上传）
- 超大 md-export 汇总（单文件超过 GitHub Contents API 约 1MB 限制）
- 爆款搜索原始 JSON 大包、产品库 `_raw` 抓取 HTML、网页抓取原文等非技能正文
- 斑点蛙调用过程文件（quote/gen 返回 JSON、调用脚本、模型目录缓存）

`order_detail.json` / `order_agg.json` 是按商品聚合的销量汇总，不含客户姓名电话地址，已上传。
