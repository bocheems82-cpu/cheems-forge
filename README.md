# CheemsForge

**给 Java 开发者和 AI 编程助手用的 COLA + DDD 脚手架。** 用一个命令生成可运行的 Spring Boot 六模块工程，再按业务域添加接口、领域模型、仓储和测试。

CheemsForge 同时提供 Python 命令行和 Codex Skill。每个生成的工程都带有 `AGENTS.md`、领域用例索引和 ArchUnit 测试，方便接手的人和 AI 找到要改的代码，并用构建验证依赖方向。

[快速开始](#快速开始) · [安装 Codex Skill](#安装-codex-skill) · [命令参考](#命令参考) · [工程结构](#工程结构) · [定制模板](#定制模板)

## 快速开始

生成器需要 **Python 3.9+**，只使用标准库。构建生成的工程需要 **JDK 17** 和 **Maven 3.6.3+**。默认模板使用 Spring Boot 3.5.16、COLA 5.0.0 和 ArchUnit 1.4.1。

克隆仓库后进入项目根目录。已经下载源码的读者可以直接进入仓库根目录。

```bash
git clone https://github.com/bocheems82-cpu/cheems-forge.git
cd cheems-forge
```

### 1. 创建一个教学服务

在 CheemsForge 旁边生成 `teaching-center`，首个领域是教学任务。目标的父目录需要存在，项目目录由生成器创建。

```bash
python3 scripts/cheems_forge.py new ../teaching-center \
  --package com.example.teaching \
  --domain teaching-task

mvn -f ../teaching-center/pom.xml clean verify
java -jar ../teaching-center/start/target/teaching-center.jar
```

### 2. 验证创建、查询和冲突处理

另开一个终端，创建一条记录并按编号查询。

```bash
curl -i -X POST http://127.0.0.1:8080/api/teaching-task \
  -H 'Content-Type: application/json' \
  -d '{"id":"T-001","name":"函数复习"}'

curl -i http://127.0.0.1:8080/api/teaching-task/T-001
```

第一次创建返回 `201`，查询返回 `200`，响应里的 `data.name` 为“函数复习”。再次提交同一编号会得到 `409`，原记录保留。名称为空返回 `400`，查询未知编号返回 `404`。

示例使用内存仓储，重启后记录清空。生成的工程可独立构建和部署，实际业务可按需替换 `id`、`name`、校验规则和存储实现。

### 3. 追加一个积分域

在运行服务的终端按 `Ctrl+C`，回到 CheemsForge 根目录执行以下命令。

```bash
python3 scripts/cheems_forge.py add-domain ../teaching-center --domain points
python3 scripts/cheems_forge.py context ../teaching-center --domain points
mvn -f ../teaching-center/pom.xml clean verify
```

现在工程里有两个独立的业务域。打开 `teaching-center/docs/domains/points.md`，可以从接口路径找到执行器、实体和接口测试。再次运行 JAR 后，积分示例的入口是 `/api/points`。

## 安装 Codex Skill

这个仓库本身就是一个 Skill。macOS 或 Linux 用户可以在名为 `cheems-forge` 的仓库根目录创建软链接。若目标已存在，先确认现有安装位置。

```bash
skills_dir="${CODEX_HOME:-$HOME/.codex}/skills"
mkdir -p "$skills_dir"
ln -s "$PWD" "$skills_dir/"
```

也可以把整个仓库目录复制到技能目录下，确保文件路径为 `skills/cheems-forge/SKILL.md`。使用软链接时，在源码仓库执行 `git pull --ff-only` 即可更新技能和模板。

在目标工作区打开新的 Codex 对话，输入 `$cheems-forge` 并说明需求。下面两条请求分别演示如何新建项目和修改已有用例。

> 使用 `$cheems-forge` 在当前工作区创建 inventory-service，包名为 com.example.inventory，首个领域为 stock-item。增加库存数量字段，禁止负库存，补齐边界测试并运行验证。

> 使用 `$cheems-forge` 定位教学任务的创建流程。给它增加截止时间，在领域层拒绝已经过期的任务，同步更新接口测试和领域说明。

其他编程助手也可以从生成项目的根 `AGENTS.md` 开始，按需读 app、domain 模块的指南和 `docs/domains/` 里的用例索引。技能的完整开发约定见 [SKILL.md](SKILL.md)。

## 命令参考

以下命令均以 `python3 scripts/cheems_forge.py` 开头。用 `--help` 查看帮助。

| 子命令 | 用途 | 写入范围 |
| --- | --- | --- |
| `new PATH --package PACKAGE --domain NAME [--group GROUP]` | 新建工程及首个业务域 | 仅新目录 |
| `add-domain PATH --domain NAME` | 给 CheemsForge 工程增加一个业务域 | 仅新增文件，目标文件冲突时停止 |
| `context [PATH] [--domain NAME]` | 列出模块、指南、源码和测试路径，可按领域名过滤 | 只读，默认当前目录 |

- 项目目录名和领域名使用小写英文单词，可带数字，用短横线分词，如 `teaching-center` 和 `teaching-task`。后者生成包名 `teachingtask`、类名前缀 `TeachingTask` 和路由 `/api/teaching-task`。
- `--package` 指定 Java 根包。Maven 的 `groupId` 默认取根包，也可以用 `--group` 单独指定。
- `add-domain` 和 `context` 面向下图的 Maven 结构。五个业务模块共享项目前缀，`start/src/main/java` 中需要有唯一的 `Application.java`，其包名与源码目录一致。已有领域增加用例时，直接扩展对应的执行器和契约。

## 工程结构

下图表示生成项目的 Maven 模块依赖，箭头从使用方指向依赖方。

```mermaid
flowchart TD
    start --> adapter
    start --> app
    start --> infrastructure
    adapter --> client
    app --> client
    app --> domain
    infrastructure --> domain
```

| 模块 | 职责 | 教学任务示例 |
| --- | --- | --- |
| `*-adapter` | HTTP 入口、错误码映射，可接入定时任务和消息消费 | `TeachingTaskController` |
| `*-client` | 服务契约、命令、查询和 DTO | `TeachingTaskService`、`CreateTeachingTaskCmd` |
| `*-app` | 分发请求、编排用例、转换结果 | `CreateTeachingTaskCmdExe`、`GetTeachingTaskQryExe` |
| `*-domain` | 业务规则、实体、只读和写入接口 | `TeachingTaskEntity`、`TeachingTaskReader`、`TeachingTaskRepository` |
| `*-infrastructure` | 实现仓储及外部系统访问 | `InMemoryTeachingTaskRepository` |
| `start` | Spring Boot 启动、配置、集成测试 | `Application`、`TeachingTaskApiTest` |

在生成项目根目录运行 `mvn clean verify`，会执行领域、HTTP 接口和 [ArchUnit 架构测试](assets/project/start/src/test/java/__path__/ArchitectureTest.java.tpl)。架构测试检查层间依赖、领域层框架依赖、查询执行器对写仓储和命令执行器的依赖，以及不同业务域之间的直接依赖。

## 定制模板

| 想改变的内容 | 修改位置 |
| --- | --- |
| 模块依赖、默认配置、架构测试、AI 项目指南 | [assets/project](assets/project) |
| 每个领域的 Java 代码、测试、用例索引 | [assets/domain](assets/domain) |
| 参数校验、变量替换、文件生成、源码索引 | [scripts/cheems_forge.py](scripts/cheems_forge.py) |
| Codex 的开发步骤和展示信息 | [SKILL.md](SKILL.md) 和 [agents/openai.yaml](agents/openai.yaml) |

模板使用 UTF-8 文本，生成器会替换路径和内容里的占位符，并移除最后的 `.tpl` 后缀。例如 `__Entity__Controller.java.tpl` 会变为 `TeachingTaskController.java`。

修改模板后，用一个新目录重复快速开始流程，验证新建项目和追加领域两条路径。模板更新仅影响之后生成的文件，现有项目单独维护。

由 **Cheems** 维护。架构与组件参考 [Alibaba COLA](https://github.com/alibaba/COLA)，架构测试使用 [ArchUnit](https://www.archunit.org/)。
