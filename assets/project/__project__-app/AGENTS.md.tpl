# 用例编排

包路径为 `app.<领域>`。ServiceImpl 实现 client 契约，分发用例并转换结果。需要多种映射时再提取 assembler。

- 写入从 `executor.command` 进入。调用实体行为并通过 Repository 保存，涉及重复提交时校验原子性和失败后状态。
- 查询从 `executor.query` 进入。注入 Reader，只暴露该用例需要的读取能力。
- 定时任务、HTTP 和消息可复用同一用例。时间规则使用 start 提供的 Clock。跨域用例在这里协调。
