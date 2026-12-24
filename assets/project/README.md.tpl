# __project__

本工程由 CheemsForge 生成，采用 COLA 六模块和按领域分包的 DDD 结构。需要 JDK 17 和 Maven。入口见 [AGENTS.md](AGENTS.md)，业务索引见 [docs/domains](docs/domains)。

```bash
mvn clean verify
java -jar start/target/__project__.jar
```

在另一个终端验证 [__Entity__](docs/domains/__route__.md) 的创建和查询。

```bash
curl -i -H 'Content-Type: application/json' -d '{"id":"A1","name":"Demo"}' http://127.0.0.1:8080/api/__route__
curl -i http://127.0.0.1:8080/api/__route__/A1
```

默认数据保存在内存中，重启清空。按实际需求替换示例的 id、name 及持久化实现。架构约束见 [ArchitectureTest](start/src/test/java/__path__/ArchitectureTest.java)。
