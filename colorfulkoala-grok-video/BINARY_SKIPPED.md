# 图片 / 视频未能上传说明

GitHub 连接器的 `push_files` / `create_or_update_file` 只接受文本；`$file:` 每次最多 4 个且必须是文本文件。
对 1×1 PNG 做了无损上传测试：无法把原始字节原样写入（会被拒绝或损坏），因此**没有上传任何图片、视频、音频**。

未上传的二进制包括（本地仍在）：

- `colorfulkoala/产品库/**/images/` 产品图（jpg/webp/png）
- `colorfulkoala/产品库/**/实拍视频/*.mp4`
- `素材库/7210/` 全部用户素材图（含 `logo位置_用户标注.png`）
- `同行爆款/videos/`、`爆款拆解/**/videos/` 及抽帧对比图
- Instagram 复刻过程中的 `.mp4` 片段
- 音频 `.wav` / `.mp3`

如需把图片和视频也放进 GitHub，请在电脑上用 `git` 或 GitHub Desktop 直接推送二进制。

## 其他未收录

- Chalovelo 产品与技能（按要求排除）
- `入职计划_2026-12.md`（入职计划，不是视频技能资料）
- `产品库/_raw/orders.pkl`（含买家昵称、电话、地址等个人信息，禁止上传）
- 超大 md-export 汇总（单文件超过 GitHub Contents API 约 1MB 限制）
- 爆款搜索原始 JSON 大包、产品库 `_raw` 抓取 HTML 等非技能正文

`order_detail.json` / `order_agg.json` 是按商品聚合的销量汇总，不含客户姓名电话地址，已上传。
