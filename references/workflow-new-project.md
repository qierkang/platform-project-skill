# New Project Workflow

> 配套必读：[state-model.md](state-model.md)、[completion-report-template.md](completion-report-template.md)、[codex-project-skills.md](codex-project-skills.md)、[ui-experience-profiles.md](ui-experience-profiles.md)、[assets-rules.md](assets-rules.md)、[name-replacement-rules.md](name-replacement-rules.md)

## Goal

Create a new `*-platform` project that closely follows `assets/templates/omni-platform/`，并通过六阶段状态机晋升到 `initialization_done`。

## Inputs

- Project Chinese name（**必须** 显式提供，否则 manifest 中文名为占位）
- Project English slug（缺省由用户场景推导，结尾必须 `-platform`）
- Target parent directory
- Optional business domain / port requirements

## Steps

### A. scaffold

1. 创建：`scripts/create-platform-project.sh <slug> <parent> "<Display Name>" "<中文名>"`
2. 校验脚本输出含 `STATE=scaffold_done`
3. 母版占位图已被脚本删除；`assets/asset-manifest.json` 与 `.asset-todo.json` 已就位，其中 required 为10张根 README 认知图，optional 为子项目按需图
4. 基础设施默认按 [shared-infrastructure-rules.md](shared-infrastructure-rules.md) 执行：优先复用共享 PostgreSQL / Redis，只在共享服务不存在或用户明确要求隔离时启用 `standalone-infra` profile。
### B. Codex readiness（**禁止跳过**）

5. 在派生项目根运行 scripts/util-verify-agent-skills.sh --baseline 与 --profiles，两者都必须看到 STATE=agent_ready_done。
6. 运行 scripts/util-verify-frontend-experience.sh --contract，必须看到 STATE=frontend_experience_contract_done；该状态只证明验收机制存在，不代表页面体验已完成。
7. 用 scripts/util-select-agent-profiles.sh 至少验证 data/react/micro/plan 路由，确认选择 ui-enterprise-react 且不会加载 GSAP。
8. 确认 `AGENTS.md` 只负责常驻项目规则和 Skill 路由，专项工作流以 `.agents/skills/` 为单一真值源。
   - 根 `AGENTS.md`：项目结构、全局边界、Skill 路由。
   - 三个子项目 `AGENTS.md`：各自入口、局部技术约束和验证方式。
9. 确认项目已生成 `.cbmignore` 与 `docs/scripts/util-codebase-memory.sh`。不得在初始化期间安装、全局注册或自动索引；仅在用户明确授权后启用项目级二进制。

### C. asset（**禁止跳过**）

10. 读 `assets/.asset-todo.json.required`，按 `image_type + locale` 逐张调用 `image_gen`：
   - 5类项目认知图全部生成 `zh-CN` 与 `en` 两套，共10张
   - 路径统一为 `assets/platform/cognition/<locale>/<filename>.png`
   - `zh-CN` 只使用简体中文标签（代码标识符除外）
   - `en` 只使用英文标签
11. 每张图落盘后立即：`scripts/register-asset.sh <project-path> <image-relative-path> [prompt-file]`
12. 跑 `scripts/verify-assets.sh <project-path>`，必须看到 `STATE=asset_done`
    - `.asset-todo.json.optional` 中的 front/mobile/server UI 与模块图不参与此必需数量
    - 只有实际生成 optional 图时，才登记到 manifest.extra 并更新对应子项目 README

### D. README 引用同步

13. 更新默认中文根 `README.md`、`assets/README.md` 与子项目 README，引用 `zh-CN` 图片。
14. 更新 `docs/README_en.md`，引用全部对应的 `en` 图片，并通过 `readme-gate.py --profile en-project`。

### E. visual acceptance（**禁止跳过**）

15. 按 `docs/testing/checklist-图片人工验收.md` 检查10张 required 和所有已生成 optional 图片。
16. 逐图运行 `scripts/record-visual-acceptance.py` 留下 reviewer、reviewed_at、当前 sha256 和7项检查结果；随后运行 `verify-visual-acceptance.py`，必须看到 `STATE=visual_acceptance_done`。

### F. validation

17. `scripts/validate-platform-project.sh <project-path>` → `STATE=validation_done`。
18. 总验证器依次执行 Agent Skills baseline、全部 Profile、前端体验契约、资产、人工图片验收、结构基线、中英文与三个子项目 README gate、默认与 `standalone-infra` Compose 校验；任一失败均输出 `STATE=validation_failed`。

### G. report

19. 按 [completion-report-template.md](completion-report-template.md) 输出最终回复。

## Stop Conditions（**任何一个触发都不能继续宣称完成**）

| 触发条件 | 状态 | 动作 |
|---|---|---|
| 任一基线 Skill 缺失、元数据无效或适配链接失效 | `agent_ready_failed` | 不允许进入 asset；修复后重跑项目 Skill 校验 |
| Profile 引用、冲突、vendor lock 或前端体验契约无效 | `agent_ready_failed` / `frontend_experience_contract_failed` | 修复契约，不得用手工说明绕过机器门禁 |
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
- Do not generate final images with Mermaid/SVG/HTML as substitutes for `image_gen`.
- Do not write `initialization_done` 在用户面前，除非 `validate-platform-project.sh` 输出 `STATE=validation_done`。
