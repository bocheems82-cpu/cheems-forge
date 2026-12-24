# __Entity__ · 用例索引

| 入口 | 执行器 | 结果 |
| --- | --- | --- |
| POST /api/__route__ | Create__Entity__CmdExe | 创建返回 201，参数错误返回 400，编号重复返回 409 |
| GET /api/__route__/{id} | Get__Entity__QryExe | 读取返回 200，查无记录返回 404 |

[实体](../../__project__-domain/src/main/java/__path__/domain/__domain__/model/entity/__Entity__Entity.java) 限制编号为 1 到 64 位英文字母、数字、短横线或下划线。名称去掉两端空白后必须有内容。内存仓储用原子插入避免重复请求覆盖已有记录。

[接口测试](../../start/src/test/java/__path__/__Entity__ApiTest.java) 覆盖成功、重复和参数错误后的数据状态。
