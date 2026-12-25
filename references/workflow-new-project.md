# New Project Workflow

> 配套必读：[state-model.md](state-model.md)、[completion-report-template.md](completion-report-template.md)、[codex-project-skills.md](codex-project-skills.md)、[docs-structure-rules.md](docs-structure-rules.md)、[ui-experience-profiles.md](ui-experience-profiles.md)、[assets-rules.md](assets-rules.md)、[image-orchestration.md](image-orchestration.md)、[name-replacement-rules.md](name-replacement-rules.md)

## Goal

Create a new `*-platform` project that closely follows `assets/templates/omni-platform/`，并通过八阶段状态机晋升到 `initialization_done`。

## Inputs

- Project Chinese name（**必须** 显式提供，否则 manifest 中文名为占位）
- Project English slug（缺省由用户场景推导，结尾必须 `-platform`）
- Target parent directory
- Optional business domain / port requirements

## Steps

### A. scaffold

1. 创建：`scripts/create-platform-project.sh <slug> <parent> "<Display Name>" "<中文名>"`
2. 校验脚本输出含 `STATE=scaffold_done`
   - 同时确认 `docs/` 使用中文标准分类，不存在新生成的 `product/engineering/delivery/testing/ai-upgrade` 平行目录。
3. 母版占位图已被脚本删除；`assets/asset-manifest.json` 与 `.asset-todo.json` 已就位，其中 required 为5张简体中文根 README 认知图，optional 为子项目按需图；不生成英文 README 或英文图片待办
4. 基础设施默认按 [shared-infrastructure-rules.md](shared-infrastructure-rules.md) 执行：优先复用共享 PostgreSQL / Redis，只在共享服务不存在或用户明确要求隔离时启用 `standalone-infra` profile。
### B. Codex readiness（**禁止跳过**）

5. 在派生项目根运行 scripts/util-verify-agent-skills.sh --baseline 与 --profiles，两者都必须看到 STATE=agent_ready_done。
6. 运行 scripts/util-verify-frontend-experience.sh --contract，必须看到 STATE=frontend_experience_contract_done；该状态只证明验收机制存在，不代表页面体验已完成。
7. 用 scripts/util-select-agent-profiles.sh 验证两条路由：
   - `--artifact implementation` 的 data/react/micro/plan 选择 ui-enterprise-react 与 ui-interaction-components 且不会加载 GSAP；
   - `--artifact prototype` 只选择 ui-prototype-html 与 baoyu-design-prototyping，不加载 frontend-development、GSAP 或 ui-polish。
8. 确认 `AGENTS.md` 只负责常驻项目规则和 Skill 路由，专项工作流以 `.agents/skills/` 为单一真值源。
   - 根 `AGENTS.md`：项目结构、全局边界、Skill 路由。
   - 三个子项目 `AGENTS.md`：各自入口、局部技术约束和验证方式。
9. 确认项目已生成 `.cbmignore` 与 `scripts/util-codebase-memory.sh`。不得在初始化期间安装、全局注册或自动索引；仅在用户明确授权后启用项目级二进制。
10. 复杂项目默认启用 Spec Kit 治理：先运行 `scripts/ensure-spec-kit.sh <project-path>` 审计划，再以相同入口加 `--apply --expect-plan <PLAN_ID>` 应用，确认 `.specify/`、Claude 集成和 Codex 集成均存在。简单项目可跳过，但必须在报告中注明。

### C. style preview（默认禁止跳过）

11. 快速读取项目事实，写 `assets/style-previews/project-overview-brief.md`。按 [image-orchestration.md](image-orchestration.md) 的 Cover 策划逻辑，为同一张项目概览大图生成5份提示词和5张 `16:9`、`normal` / `1K` PNG 候选；后端支持时优先并行或 batch 渲染，再串行登记结果。
12. 记录每张图的 ISO 开始/结束时间、耗时和生成模式，逐张运行 `scripts/record-style-preview.py`；再运行 `verify-style-previews.py`，必须看到 `STATE=style_preview_done`。5张候选不得登记到正式 manifest、README 或 visual acceptance。
12. 在回复中展示5张候选、编号、风格元数据、逐图耗时、平均耗时和总墙钟时间，并明确暂停等待用户选择。不得创建 `style-direction.md`；除非当前用户明确授权跳过预览/直接指定风格，否则不得继续。

### D. style direction（**禁止跳过**）

13. 用户选择后，一次性确认 palette、颜色调整、rendering、mood、typography、text level、reference、required/optional 范围和场景内布局变化权限。正式内容固定使用简体中文，不再询问英文范围。
14. 由 `assets/style-direction.template.md` 生成 `assets/style-direction.md`，记录选择、project facts、scene routing、5份 preview prompt 路径和 final image rules；运行 `verify-style-direction.py`，必须看到 `STATE=style_direction_done`。
15. 当前用户明确“跳过预览/按指定风格直接生成”时，记录 `preview_mode: skipped`、`selected_preview: direct` 和用户授权原文；仍须完成 `style-direction.md` 与两个 verifier。

### E. asset（**禁止跳过**）

16. 读 `assets/.asset-todo.json.required`，按 `image_type` 逐张调用 Codex 原生 `imagegen`，每份正式提示词必须继承 `style-direction.md`：
   - 5类项目认知图只生成 `zh-CN`，共5张
   - 路径统一为 `assets/platform/cognition/zh-CN/<filename>.png`
   - 所有标题和标签使用简体中文，仅代码标识符保留英文
   - 不生成 `en` 目录、英文图片或英文 README
   - `project-hero` 用 Cover 构图；其余4类用 Infographic 信息组织；XHS/Comic 仅用于已确认 optional 场景
17. 每张图落盘后立即：`scripts/register-asset.sh <project-path> <image-relative-path> <saved-prompt-file>`
18. 跑 `scripts/verify-assets.sh <project-path>`，必须看到 `STATE=asset_done`
    - `.asset-todo.json.optional` 中的 front/mobile/server UI 与模块图不参与此必需数量
    - 只有实际生成 optional 图时，才登记到 manifest.extra 并更新对应子项目 README

### F. README 引用同步

19. 更新中文根 `README.md`、`assets/README.md` 与子项目 README，引用 `zh-CN` 图片；不创建 `docs/README_en.md`。

### G. visual acceptance（**禁止跳过**）

20. 按 `docs/测试与验收/checklist-图片人工验收.md` 检查5张 required 和所有已生成 optional 图片；5张低清预览不进入本阶段。
21. 逐图运行 `scripts/record-visual-acceptance.py` 留下 reviewer、reviewed_at、当前 sha256 和7项检查结果；随后运行 `verify-visual-acceptance.py`，必须看到 `STATE=visual_acceptance_done`。

### H. validation

22. `scripts/validate-platform-project.sh <project-path>` → `STATE=validation_done`。
23. 总验证器依次执行 Agent Skills baseline、全部 Profile、前端体验契约、风格预览、视觉方向、资产、人工图片验收、结构基线、中文根 README 与三个子项目 README gate、默认与 `standalone-infra` Compose 校验；任一失败均输出 `STATE=validation_failed`。

### I. report

24. 按 [completion-report-template.md](completion-report-template.md) 输出最终回复。

## Stop Conditions（**任何一个触发都不能继续宣称完成**）

| 触发条件 | 状态 | 动作 |
|---|---|---|
| 任一基线 Skill 缺失、元数据无效或适配链接失效 | `agent_ready_failed` | 不允许进入 asset；修复后重跑项目 Skill 校验 |
| Profile 引用、冲突、vendor lock 或前端体验契约无效 | `agent_ready_failed` / `frontend_experience_contract_failed` | 修复契约，不得用手工说明绕过机器门禁 |
| 5张预览/提示词未完成且无当前用户明确跳过授权 | `style_preview_failed` | 展示候选并等待用户，不得进入正式资产 |
| 用户未选择且 `style-direction.md` 未形成 | `style_direction_failed` | 一次性完成确认；不得自行挑选或批量生图 |
| 任一 image_gen 失败或被跳过 | `asset_failed` | 不允许进入 README 同步阶段；回复明确列出未生成的 image_type |
| `verify-assets.sh` 报 hash 命中模板黑名单 | `asset_failed` | 该图必须重新 image_gen |
| `verify-assets.sh` 报"孤儿图" | `asset_failed`（warn 升级为 fail） | 必须把图加进至少一个 README，或从 manifest 中剔除 |
| 任一图没有当前 hash 对应的人工验收 PASS 记录 | `visual_acceptance_failed` | 重新检查图片并留证，不得用机器 gate 代替人工判断 |
| Agent、资产、结构或 README 任一子门禁 FAIL | `validation_failed` | 修复后重跑总验证器 |
| docker compose config 非零 | `validation_failed` | 修复 docker-compose.yml |
| README gate `pass:false` | `validation_failed` | 修复 README |

## Output Contract

最终产物：

- 根 `README.md / AGENTS.md / CLAUDE.md / START-HERE.md / VERSION.md / LICENSE`（`LICENSE` 随 omni-platform 母版自带 MIT，缺失会被 `check-project-baseline.sh` 判 FAIL）
- `.agents/skills/manifest.json` 与其中声明的8个 baseline Skill、可选 UI Profile Skill、`agents/openai.yaml`、按需 `references/`
- `scripts/util-verify-agent-skills.sh`、`scripts/util-select-agent-profiles.sh`、`scripts/util-verify-frontend-experience.sh`
- `assets/asset-manifest.json`（required 全部 generated_at != null）
- `assets/.asset-todo.json`（可选保留作为审计痕迹，或在 initialization_done 后删除）
- `<base>-front / <base>-mobile / <base>-server`
- `docker-compose.yml`、`docs/`
- `graphify-out/GRAPH_REPORT.md`（实际跑过 graphify 时）

## Important Limits

- Do not create a new structure from memory when the bundled template exists.
- Do not leave visible `omni-platform` residue unless the project itself is still named `omni-platform`.
- Do not place README display images in fenced code blocks.
- Do not generate final images with Mermaid/SVG/HTML as substitutes for Codex-native `imagegen`.
- Do not write `initialization_done` 在用户面前，除非 `validate-platform-project.sh` 输出 `STATE=validation_done`。

## 0.9.0 执行边界

升级、Spec Kit 与母版同步默认只计划。审核后使用相同选项加 `--apply --expect-plan <PLAN_ID>`；完整项目 Skills 迁移另加 `--with-agent-skills`。操作与恢复契约见 `references/upgrade-safety.md`。
