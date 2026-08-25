# Snapshot: `regression-demo-platform` 派生回归

> 当前 `0.5.0` 回归证据。所有过程产物只写入 Skill 自身 `tmp/derived-regression/`。

## 执行命令

```bash
bash scripts/run-derived-regression.sh --full
```

## 派生产物

- 根项目：`regression-demo-platform`
- 三端目录：`regression-demo-front`、`regression-demo-mobile`、`regression-demo-server`
- 根接手文件：`README.md`、`AGENTS.md`、`CLAUDE.md`、`START-HERE.md`、`LICENSE`
- Agent Skills：manifest schema v3 声明生成器来源、project-local-only 路由、8个 baseline Skill、确定性 UI Profile 与 vendor lock
- Codebase Memory：只生成项目内安全包装器，不安装、不注册、不自动索引
- Graphify：无 Edit/Write 自动 Hook；提供显式 doctor/build/status/verify 命令，初始状态为 `graphify_not_built`

## 图片资产契约

`.asset-todo.json` 包含：

- `required`：5类项目认知图 × 2语言，共10张
  - `project-hero`
  - `business-collaboration-flow`
  - `system-architecture`
  - `ticket-status-flow`
  - `deployment-integration-topology`
- `optional`：front、mobile、server 各自的 UI 图和模块图，共6类按需定义

回归脚本只对5张预览与10张 required 使用显式 `ci-fixture` 验证 manifest、hash、README 引用与状态机；它们不是最终视觉交付。真实项目仍必须先由用户选择视觉方向，再使用 Codex 原生 `imagegen`。

## 正负向覆盖

- 默认 Agent Skill 校验检查全部发现的 Skill
- baseline 校验8个初始化必需 Skill；profiles 校验15个已声明 Skill、Profile、vendor lock 和本地 checksum
- Profile 选择器覆盖 React 数据端、框架中立数据端、标准微交互、advanced motion、review polish 与非法枚举
- frontend experience contract、pending 负向状态和完整证据正向状态均已验证
- vendor policy 被改成允许 Hook、或本地外部 Skill 被篡改时均会失败
- 缺失 baseline Skill、LICENSE、Profile 选择器，或把 docs/ 替换成普通文件均会失败
- 未生成 required 图片会输出 `STATE=asset_failed`
- `ci-fixture` 未显式开启测试开关时会被拒绝
- 图片未留下当前 hash 对应的人工验收证据时会被拒绝
- 英文 README 缺少必需章节时 `en-project` gate 会失败
- required 中文图未被根 README 引用时会被拒绝
- Codebase Memory 越界路径和整个项目根索引均会被拒绝
- 默认与 `standalone-infra` Compose 配置均通过
- `pnpm install` 与 front/mobile/server 三端构建均通过

## 最终状态

```text
STATE=agent_ready_done
STATE=frontend_experience_contract_done
STATE=frontend_experience_done
STATE=asset_done
STATE=visual_acceptance_done
STATE=baseline_done
STATE=validation_done
STATE=regression_done
```

完整日志位于 `tmp/final-full-regression.log`。
