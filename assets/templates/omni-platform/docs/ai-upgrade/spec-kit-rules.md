# Spec Kit 项目治理速查

## 自然语言触发

更短触发词：`项目治理` 只做 constitution，`需求规划` 做 specify → plan → tasks，`规范实现` 做 implement → converge。

- **梳理项目原则 / 定项目方向 / 建立项目宪章**：只执行 constitution，完成后停止，不改业务代码。
- **按项目规范规划 / 把需求拆解清楚**：执行 specify → plan → tasks，默认停在任务清单。
- **按项目规范实现 / 继续完成 Spec Kit 任务**：执行 implement → converge，并保留验证证据。

## 首次启用

在项目根目录执行：

```bash
scripts/ensure-spec-kit.sh <project-path>
```

该脚本只补齐 `.specify/` 和 Claude/Codex 集成，不覆盖已有宪章、规格、计划、任务或业务代码。

## 命令映射

| 阶段 | Claude Code | Codex CLI |
|---|---|---|
| 项目原则 | `/speckit-constitution` | `$speckit-constitution` |
| 规格 | `/speckit-specify` | `$speckit-specify` |
| 计划 | `/speckit-plan` | `$speckit-plan` |
| 任务 | `/speckit-tasks` | `$speckit-tasks` |
| 实施 | `/speckit-implement` | `$speckit-implement` |
| 收敛 | `/speckit-converge` | `$speckit-converge` |
