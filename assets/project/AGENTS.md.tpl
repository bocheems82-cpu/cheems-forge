# __project__ · 工程导航

根包 `__package__`，JDK 17，Spring Boot 3.5，COLA 5，单进程。先按需求定位一个用例，读对应的实现和测试。代码中的用例名和状态转移是业务事实来源。

| 工作 | 从哪个位置进入 | 边界 |
| --- | --- | --- |
| HTTP、定时任务、消息消费 | __project__-adapter 的 web、job、listener | 只经 client 调用用例，调度在 start 开启 |
| 服务接口、Cmd、Qry、DTO | __project__-client 的 api、dto | 契约对调用方可见 |
| 用例编排、错误转换 | [__project__-app](__project__-app/AGENTS.md) | 一个动作定位到一个 Executor |
| 规则、状态、仓储与网关接口 | [__project__-domain](__project__-domain/AGENTS.md) | 每个领域独立 |
| 持久化、外部 API | __project__-infrastructure | 实现领域接口 |
| 配置和测试 | start 的 Application、config、src/test | 启动与装配 |

用 `rg --files -g '*CmdExe.java' -g '*QryExe.java' -g '*Job.java' -g '*ApiTest.java'` 查看当前用例。首个创建用例从 `Create__Entity__CmdExe` 开始。新增领域时查阅 `docs/domains/` 下的业务说明，按当前需求调整示例字段、规则和错误码。

改动后从根目录执行 `mvn clean verify`。先检查 `ArchitectureTest` 的违规路径，再调整依赖。同步维护受影响的业务说明和测试。
