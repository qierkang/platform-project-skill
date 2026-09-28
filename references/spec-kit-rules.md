# Spec Kit 项目治理与自然语言路由

本规则把 GitHub Spec Kit 接入 `platform-project-skill`。Spec Kit 负责项目宪章、需求规格、技术计划、任务拆解和收敛检查；`platform-project-skill` 负责项目识别、非侵入边界、AI 接手层和交付门禁。两者职责不能混用。

## 一句话触发词

更短时可以直接说：`项目治理`（只做 constitution）、`需求规划`（做 specify → plan → tasks）、`规范实现`（做 implement → converge）。

### 1. 项目原则 / 项目方向

以下自然语言等价于 **constitution-only**：

- “先梳理这个项目的原则”
- “帮我定项目方向”
- “建立项目宪章”
- “先把老项目的工程规范定下来”

执行顺序：

1. 先运行 `scripts/inspect-project.sh <project-path>`，确认仓库边界、语言、服务和现有文档。
2. 如果项目没有 `.specify/`，先运行 `scripts/ensure-spec-kit.sh <project-path>` 审计划，再以 `--apply --expect-plan <PLAN_ID>` 应用；不修改业务代码。
3. 读取 README、AGENTS、CLAUDE、升级报告和关键构建入口。
4. 执行 `speckit-constitution` 工作流，写入 `.specify/memory/constitution.md`。
5. 输出原则摘要、未决问题和修改清单。

此触发词完成后必须停下，不能自动进入需求实现、重构、部署或发布。

### 2. 需求规划

以下自然语言等价于 **specify → plan → tasks**：

- “按项目原则规划这个需求”
- “把这个功能按规范拆解”
- “先出规格、方案和任务，不要写代码”

如果项目宪章不存在，先补 constitution；规划阶段默认不执行实现。

### 3. 按规范实施

以下自然语言等价于 **implement → converge**：

- “按项目规范实现这个功能”
- “继续完成这个 Spec Kit 任务”
- “按任务清单开发并收敛”

实施前必须检查 `spec.md`、`plan.md`、`tasks.md` 和 checklist；实施后必须运行 converge。用户没有明确授权实现时，只完成规划阶段。

## 项目初始化与集成

Spec Kit CLI 是全局工具，但项目产物必须项目本地化。首次启用时执行：

```bash
scripts/ensure-spec-kit.sh /absolute/path/to/project
scripts/ensure-spec-kit.sh /absolute/path/to/project --apply --expect-plan <PLAN_ID>
```

第一条只计划，第二条应用；项目有 `.gitignore` 时需要自己的 Git 工作树。该脚本会：

- 检查 `specify` CLI；
- 在调用方所属项目的 `tmp/` 隔离准备 Spec Kit，不在业务目录运行强制初始化；
- 安装 Claude Code 和 Codex 两个项目集成（只补缺失集成）；
- 使用 `specify integration status --json` 验证；
- 不覆盖已存在的规格、计划、任务、宪章或业务代码。

dry-run 不输出 READY；CLI 安装失败或状态异常不允许降级成成功。预演可能创建隔离暂存文件；文件恢复、路径边界和依赖条件见 [upgrade-safety.md](upgrade-safety.md)。

已有项目默认仍遵守非侵入升级边界。只有用户明确说“初始化 Spec Kit / 建项目原则 / 补项目宪章”时，才运行 bootstrap。

## 老项目推荐启动语句

```text
帮我按项目规范梳理这个老项目：先检查现状，补齐 AI 接手层并初始化 Spec Kit，只建立项目原则，不改业务代码。
```

如果用户只说“开始开发”，先判断是否已有项目宪章和规格链路；缺失时先报告缺口，不要假装已经完成 Spec Kit 流程。

## 调用名映射

| 阶段 | Claude Code | Codex CLI |
|---|---|---|
| 项目原则 | `/speckit-constitution` | `$speckit-constitution` |
| 规格 | `/speckit-specify` | `$speckit-specify` |
| 计划 | `/speckit-plan` | `$speckit-plan` |
| 任务 | `/speckit-tasks` | `$speckit-tasks` |
| 实施 | `/speckit-implement` | `$speckit-implement` |
| 收敛 | `/speckit-converge` | `$speckit-converge` |

自然语言路由只是缩写入口，不能绕过各阶段的前置条件、checklist、宪章约束和验证报告。
