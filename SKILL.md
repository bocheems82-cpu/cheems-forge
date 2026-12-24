---
name: cheems-forge
description: 用 CheemsForge 创建或扩展 COLA 六模块、DDD 分域和命令查询分离的 Java 工程。适用于生成项目、添加独立业务域，以及定位或修改这类项目的接口、定时任务、领域规则和 ArchUnit 约束。
---

# CheemsForge

将下文的 `$FORGE_DIR` 设为当前 SKILL.md 所在目录的绝对路径。项目路径以用户指定的工作区为准。先从仓库根目录、AGENTS.md、pom.xml 和已有测试确认工程约定。只有用户要求创建项目或新增独立业务域时才使用对应生成命令。

## 定位用例

用 `python3 "$FORGE_DIR/scripts/cheems_forge.py" context /path/to/project` 读取模块、包名、领域说明和源码清单。可加 `--domain teaching-task` 筛选。按需读模块 AGENTS.md 与 `docs/domains/<领域>.md`，通过调用方和测试确认当前行为。

- 入口在 adapter 的 web、job、listener、rpc 或 websocket。入口依赖 client。定时任务把时钟与调度放在 start，应用层选取一轮执行的时间，领域层判断状态转换。考虑重复执行与并发写入。
- client 放公开服务、命令、查询和 DTO。app 的 ServiceImpl 协调返回值，一个具体用例定位到对应 CmdExe 或 QryExe。查询依赖只读 Reader。跨领域工作流放在 app。
- domain 按业务组织实体、值对象、规则和端口。Repository 用于本域数据，Gateway 用于外部能力，技术实现落到 infrastructure。保留已有业务错误和事务语义。
- start 装配模块，定位 ArchitectureTest 和接口测试。修改规则时先用领域测试表达边界，再从实际入口验证。

## 新项目与新领域

脚本使用 Python 3.9+ 标准库，新项目需要 JDK 17 和 Maven。下面的命令使用示例值，替换成用户的项目路径、包名和领域。新目录的父目录应已存在。

```bash
python3 "$FORGE_DIR/scripts/cheems_forge.py" new /path/to/teaching-center --package cn.example.teaching --domain teaching-task
python3 "$FORGE_DIR/scripts/cheems_forge.py" add-domain /path/to/teaching-center --domain points
```

新建工程的 Maven groupId 默认取基础包，可用 `--group` 指定。项目与领域名使用小写英文和短横线。生成器为每个领域提供创建、查询、内存仓储、测试和索引。按真实需求调整实体、字段、接口和规则，保持文档和测试同步。现有领域加用例时直接沿用相邻代码。生成器遇到已有文件会拒绝写入。

CheemsForge 工程包含同名前缀的 client、adapter、app、domain、infrastructure 和独立 start，启动类位于基础包。

## 验证

从项目根目录运行 `mvn clean verify` 或仓库指定的等效命令。查看具体失败依赖，保留 ArchUnit 约束。给出变更入口、验收结果和采用的示例假设。
