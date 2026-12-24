# 领域建模

以 `domain.<领域>` 聚合模型和端口。业务判断放在 model/entity、model/valobj 或领域服务。多个状态和事件相互制约时可用 COLA 状态机。

Repository 描述本域持久化，Reader 仅提供读取，Gateway 描述外部能力。技术实现放到 infrastructure。领域间通过应用层协调。

在根目录运行 `mvn -pl __project__-domain test` 验证领域规则。
