# Muse 官方示例与提示词整理

整理日期：2026-12-24  
整理人：小极

## 先说明：官方有没有提示词库？

截至整理日期，我在 Meta、Muse 和 AI at Meta 的官方页面中，**没有找到官方发布的 Muse 提示词库或提示词包**。

Muse 官方小企业页面明确表示，使用 Muse 不需要复杂提示词；官方提供的是使用示例和操作指南。因此，这份文件把内容分成两类，避免混淆：

1. **官方原文示例**：官方页面中明确写出的用户请求或 Prompt。
2. **根据官方用例改写的提示词模板**：场景来自官方页面，但具体措辞是我整理成可以直接发送给 Muse 的版本，**不是官方原文**。

---

## 一、官方原文示例

### 1. 预订房间

官方 Connector Guidelines 中的示例用户请求：

> Book a room for two in Portland, December 4–6, under $500 total, with free cancellation.

中文意思：

> 帮我预订一间波特兰的双人房，日期是 12 月 4 日到 6 日，总价不超过 500 美元，并可以免费取消。

这个示例体现了官方推荐的任务表达方式：人数、地点、日期、预算和取消条件都写清楚。

来源：https://platform.muse.ai/docs

### 2. 把图片变成数独游戏

Muse Spark 官方介绍页中的演示 Prompt：

> Can you turn this into a sudoku game that I can play in the web?

中文意思：

> 你能把这个变成一个可以在网页上玩的数独游戏吗？

来源：https://ai.meta.com/blog/introducing-muse-spark-msl/?_fb_noscript=1

### 3. 咖啡机交互教程

Muse Spark 官方介绍页中的演示 Prompt：

> Identify the key components of the coffee machine and grinder, and create an interactive tutorial of using this machine to make a latte with a simple webpage, when I hover on the steps, it will highlight bounding boxes of the components.

中文意思：

> 识别咖啡机和磨豆机的关键部件，并用一个简单的网页创建一个交互式教程，教我如何用这台机器制作拿铁；当我把鼠标悬停在步骤上时，高亮显示相应部件的边界框。

来源：https://ai.meta.com/blog/introducing-muse-spark-msl/?_fb_noscript=1

### 4. 根据个人健康情况标注食物

Muse Spark 官方介绍页中的演示 Prompt：

> I am pescatarian with high cholesterol. Put green dots on recommended food and red dots on not recommended food. Don’t duplicate dots and make sure the dots are localized properly. When hovering over the dot, show personalized justification and “health score” out of 10, along with calories and carbs, protein, and fat. Health score numbers should appear right above the dot without hovering. The description that shows when hovering should go above all other dots.

中文意思：

> 我是吃鱼素食者，胆固醇偏高。请在推荐食物上标绿点，在不推荐食物上标红点。不要重复标记，并确保标记位置准确。鼠标悬停时，显示个性化理由、满分 10 分的健康评分，以及热量、碳水化合物、蛋白质和脂肪含量。健康评分数字应直接显示在圆点上方，无需悬停。悬停说明应显示在所有其他圆点之上。

来源：https://ai.meta.com/blog/introducing-muse-spark-msl/?_fb_noscript=1

### 5. 分析瑜伽动作

Muse Spark 官方介绍页中的演示 Prompt：

> For both images, show me which muscles are being stretched and its difficulty. When hovering over the dot, tell me more about the muscle group with how to fix my form. I want to get better at yoga. Make a side by side with my partner, and rate both of us on a scale of 1 to 10.

中文意思：

> 对于这两张图片，告诉我正在拉伸哪些肌肉，以及动作难度。鼠标悬停在圆点上时，详细介绍该肌肉群以及如何纠正姿势。我想提高瑜伽水平。把我和搭档的照片并排展示，并给我们两个人的动作打分，满分 10 分。

来源：https://ai.meta.com/blog/introducing-muse-spark-msl/?_fb_noscript=1

---

## 二、根据官方用例改写的提示词模板

以下模板中的场景均来自 Muse 官方页面。具体句子为整理改写，并非 Meta 官方原文。

### A. 效率：邮箱、日历、文件

官方场景：管理收件箱、协调日历、处理客户服务、整理云端文件。

#### 1. 整理收件箱

> 帮我整理最近【时间范围】的邮件，按重要程度分类，标出今天必须回复的邮件，并为需要回复的邮件起草回复。先不要发送，等我确认。

#### 2. 协调日历

> 检查我【日期范围】的日历，找出时间冲突和可以安排专注工作的时间。提出调整方案，先不要修改，等我确认。

#### 3. 处理客户服务

> 帮我处理【公司/服务】的【退款/账单/预约】问题。先查清流程和所需信息；涉及提交、付款或取消时，先让我确认。

#### 4. 整理云端文件

> 帮我整理【云端存储/文件夹】里的文件，按【项目/日期/类型】分类，找出重复文件和命名不清楚的文件。先给我整理方案，不要直接删除或移动。

来源：https://muse.ai/uses/productivity

### B. 财务：预算、订阅、省钱

官方场景：分析账单并制定预算、建立省钱追踪器、找出不需要的订阅、帮助出售物品。

#### 5. 分析消费并制定预算

> 分析我【时间范围】的消费记录，找出主要支出类别和异常消费，并帮我制定一个每月【金额】以内的预算方案。

#### 6. 建立省钱目标追踪器

> 我想在【日期】前存够【金额】用于【目标】。帮我计算每月需要存多少钱，并做一个可以持续更新的追踪器。

#### 7. 检查不需要的订阅

> 帮我找出正在付费的订阅，列出价格、续费日期和最近使用情况，并建议哪些可以取消。取消前先让我确认。

#### 8. 帮我出售物品

> 我想出售【物品】。帮我查看 Marketplace 上类似物品的价格，建议合适的售价，并起草商品描述。发布或回复买家前先让我确认。

来源：https://muse.ai/uses/finance

### C. 健康与健身

官方场景：制定训练计划、连接健康应用、把收藏的健身内容变成计划、追踪营养。

#### 9. 制定训练计划

> 根据我的目标【目标】、每周可训练【天数】天和现有器材【器材】，帮我制定一个【周数】周的训练计划，并设置提醒。

#### 10. 根据恢复状态调整训练

> 结合我的睡眠、活动和恢复数据，判断我今天适合正常训练、降低强度还是休息，并说明原因。

#### 11. 把收藏内容变成健身计划

> 把我收藏的健身帖子整理成一个可以执行的每周计划，合并重复动作，并根据我的时间和器材做调整。

#### 12. 营养与食谱

> 根据我的口味和饮食限制，帮我安排【天数】天的餐食，生成食谱和购物清单。下单购买食材前先让我确认。

来源：https://muse.ai/uses/fitness

### D. 购物：比价、价格追踪、退货

官方场景：寻找优惠、在 Marketplace 买卖物品、追踪价格、处理退货和退款。

#### 13. 寻找最划算的商品

> 我想买【商品】，预算是【金额】。帮我在不同商家之间比较总价、评价、配送时间和退货政策，先不要下单。

#### 14. Marketplace 买卖

> 帮我留意 Marketplace 上【商品】的合适 listings，预算不超过【金额】。找到合适的先告诉我，联系卖家或议价前让我确认。

#### 15. 追踪价格

> 帮我追踪【商品/机票/活动票】的价格。如果价格降到【金额】以下，或者开始打折，就通知我。不要直接购买。

#### 16. 处理退货或退款

> 帮我处理【订单】的退货/退款。先查清商家政策、截止日期和所需材料；提交申请前让我确认，并持续跟进结果。

来源：https://muse.ai/uses/shopping

### E. 小企业与内容创作

官方场景：定时任务、产品图生成、语音头脑风暴、Spaces 互动工具，以及连接 Instagram、Facebook、Meta 广告账户和其他业务工具。

#### 17. 产品图优化

> 根据我上传的产品照片，生成四种不同风格的产品图，分别适合【Marketplace/网站/社交媒体】。保持产品外观、颜色和细节不变。

#### 18. 业务头脑风暴

> 我经营【业务类型】，目标客户是【人群】。帮我头脑风暴【数量】个营销活动想法，并按成本、执行难度和预期效果排序。

#### 19. 制作业务工具

> 帮我做一个【订单追踪器/客户管理页/活动日历】，需要包含【字段和功能】，让我以后可以持续更新和使用。

#### 20. 定时业务检查

> 每个【频率】在【时间】帮我检查【销售/广告/客户消息】，总结重要变化和需要我处理的事情。不要直接发布、回复或修改广告。

来源：https://muse.ai/business

### F. 官方香港发布页中的生活场景

官方场景：把收藏的食谱 Reel 变成购物清单、整理收件箱和家庭日历、查电影票、找餐厅、规划旅行。

#### 21. 食谱 Reel 转购物清单

> 把我收藏的这个食谱 Reel 转换成【人数】人份的购物清单，合并重复食材，并按超市区域分类。

#### 22. 邮箱与家庭日历

> 帮我整理收件箱，找出需要回复的邮件、重要日期和截止事项，并把需要加入家庭日历的事项先列给我确认。

#### 23. 查电影票

> 帮我查明天在【地点】看【电影】的场次，需要【人数】张票，优先选择【时间/座位/价格】合适的场次。订票前先让我确认。

#### 24. 找餐厅

> 帮我找【地点】附近适合【人数】人的【菜系】餐厅，人均预算【金额】以内。比较评分、距离和可预订时间，预订前先让我确认。

#### 25. 规划旅行

> 我计划去【目的地】旅行，日期是【日期范围】，同行人数【人数】。帮我比较交通、住宿和活动方案，并整理成行程。预订前先让我确认。

来源：https://business.meta.com/news/muse-is-now-available-in-hk/?locale=en_GB

---

## 三、从官方示例总结出的通用提示词公式

官方示例反复出现的结构是：

> **目标 + 对象/地点 + 日期或时间 + 人数/数量 + 预算或限制 + 输出方式 + 需要我批准的步骤**

可以直接套用：

> 帮我【完成什么目标】。条件是【地点、日期、人数、预算、偏好】。请先【调查/比较/起草】，把结果整理成【清单/表格/计划】。涉及【发送、付款、预订、发布、删除】时，先让我确认再执行。

### 例子

> 帮我规划一次去东京的旅行。日期是 2027 年 1 月 10 日到 15 日，两个人，住宿和交通总预算不超过 15,000 元。请比较航班、酒店和主要活动，整理成每日行程。预订或付款前先让我确认。

---

## 四、官方来源

- Muse 官方介绍：https://ai.meta.com/muse/
- Muse 小企业页面：https://muse.ai/business
- Muse 效率用例：https://muse.ai/uses/productivity
- Muse 财务用例：https://muse.ai/uses/finance
- Muse 健身用例：https://muse.ai/uses/fitness
- Muse 购物用例：https://muse.ai/uses/shopping
- Meta 香港发布新闻：https://business.meta.com/news/muse-is-now-available-in-hk/?locale=en_GB
- Muse Connector Guidelines：https://platform.muse.ai/docs
- Muse Spark 官方介绍：https://ai.meta.com/blog/introducing-muse-spark-msl/?_fb_noscript=1

## 更新说明

这份文件保存的是 2026-12-24 时能从官方公开页面确认的示例。以后如果 Meta 发布正式提示词库，或者官方用例页面更新，可以在这份文件基础上继续补充，并保留来源链接和整理日期。
