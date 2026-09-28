# Omni Platform — Claude 规则文件

## 项目信息

- **项目名**：Omni Platform（通用平台项目初始化模板）
- **项目根目录**：当前工作树根（以 `git rev-parse --show-toplevel` 为准）
- **用途**：验证平台型项目母版的新初始化规则

## 项目结构

```text
omni-platform-server/    服务端
omni-platform-front/     管理后台
omni-platform-mobile/    移动端
assets/                  架构图、设计图、流程图
docs/                    需求、设计、架构、测试、部署、接口、交付文档
```

## 启动与部署

- 根目录 `docker-compose.yml` 负责统一编排
- 子项目 `Dockerfile` 负责各自构建
- 默认复用共享 PostgreSQL / Redis；仅在共享基础设施不可用或明确要求隔离时启用 `standalone-infra`
- 本项目默认只面向 `local / dev` 场景验证

## 首次接手建议

1. 先看 `START-HERE.md`
2. 再看 `README.md`
3. 再看 `docs/INDEX.md`
4. 按任务进入三个子项目目录，不要默认通读全部 docs

## Spec Kit 自然语言路由

- 更短触发词：`项目治理` 只做 constitution，`需求规划` 做 specify → plan → tasks，`规范实现` 做 implement → converge。
- “梳理项目原则 / 定项目方向 / 建立项目宪章”：只执行 constitution，完成后停止，不改业务代码。
- “按项目规范规划 / 把需求拆解清楚”：执行 specify → plan → tasks，默认停在任务清单。
- “按项目规范实现 / 继续完成 Spec Kit 任务”：执行 implement → converge，并保留验证证据。
- 首次启用前先运行 `scripts/ensure-spec-kit.sh <project-path>` 审计划，再以 `--apply --expect-plan <PLAN_ID>` 应用；不覆盖已有 `.specify/`、spec、plan、tasks、constitution。

## 任务范围与数据变更

多文件实现前按 `karpathy-guidelines` 建任务范围快照，收尾运行 `scripts/util-verify-task-scope.py check`。越界不得自行扩大白名单。

数据库变更沿用现有唯一迁移体系；先读后端 Skill 的 `references/database-migrations.md`。本项目骨架不安装 Alembic、不自动连接或同步数据库。
