# Changelog

## Unreleased

- 新项目 docs 改为中文优先的七类结构；老项目仅在显式 `--with-platform-docs` 时补齐，并保留已有目录与旧 `docs/ai-upgrade` 兼容路径。
- 派生项目默认改为中文单语：只保留中文根 README 与5张 `zh-CN` 必需认知图，不再生成英文 README、英文图片、英文提示词和英文验收门禁。
- Taste 项目级适配增加 Design Read、三档改版模式、三个视觉调节值、反模板化检查和 pre-flight；不引入上游安装器、依赖默认值、强制 image-to-code 或正式图片所有权。

## 0.6.0 - 2026-08-10

- 新增固定来源的 Baoyu Design HTML 原型适配：只处理高保真原型、线框、交互探索和设计系统预览，禁止替代生产代码或正式位图。
- UI Profile 新增 artifact 事实和 ui-prototype-html 隔离路由；prototype/wireframe/design-system 不再叠加生产实现、GSAP 或 ui-polish。
- 新增 Baoyu 场景策划编排层：Cover / Infographic / optional XHS / optional Comic，最终统一由 Codex 原生 `imagegen` 渲染。
- 新增5张低清风格预览、用户选择或显式跳过授权、`style-direction.md`、`style_preview_done` 和 `style_direction_done` 机器门禁。
- 模板提示词取消统一白底蓝绿橙硬编码，正式图继承项目视觉方向；派生回归覆盖预览、未选择、已选择与授权跳过。

## 0.5.0

### 新增

- 8个 baseline Skill：新增项目内安全 Handoff 与 UI Experience Orchestrator。
- 确定性 UI Profile 和选择器，按 surface、stack、motion、phase 路由。
- Ant Design、GSAP、Taste、UI UX Pro Max、Impeccable、Handoff 的固定来源与本地安全适配。
- data-product-ux 数据产品体验能力。
- 前端体验验收清单、证据 JSON、contract 门禁与 frontend_experience_done 状态。
- vendor-skills.lock.json 固定来源 commit、许可证、本地 checksum、第三方 notice 和安全策略。

### 改造

- Skill manifest 升级为 schema v2，并验证 Profile 引用、冲突和外部来源。
- 初始化总验证新增全部 Profile 与前端体验契约检查。
- Handoff 只写 docs/delivery/handoffs；Impeccable 不带 Hook；Ant Design 和 GSAP 不自动安装。
- 明确排除 Headroom，不增加代理、MCP 或用户级配置。
- 根 README 与生成项目 README 新增完整能力介绍、动态 Profile 说明、GitHub 来源链接、安全适配边界和 UI 验收流程。
- 刷新母版依赖与锁文件至已修复的 Fastify、`fast-uri`、`find-my-way` 和 PostCSS 版本，高危依赖审计归零。


## 0.4.0

### 新增

- **Codex 项目级 Skill 基线**：新增 manifest，包含 karpathy-guidelines、frontend-development、frontend-code-review、backend-development、backend-code-review、project-verification 6 个按需 Skill。
- **Codex 展示元数据**：每个项目 Skill 新增 `agents/openai.yaml`，提供 display name、short description 和 default prompt。
- **Agent Skill 完整性门禁**：默认校验全部发现的 Skill，`--baseline` 按 manifest 校验初始化必需集合。
- **统一总验证器**：新增 `scripts/validate-platform-project.sh`，独占 `STATE=validation_done/failed`。
- **派生回归**：新增 `scripts/run-derived-regression.sh`，覆盖正负向 Skill、必需文件、MCP 越界、资产状态、README、Compose、安装与构建。
- **两层图片契约**：根 README 固定5类项目认知图 × 2语言；front/mobile/server UI 与模块图降为按需项。
- **图片人工验收门禁**：新增清单、逐图留证、hash 绑定和 `visual_acceptance_done/failed` 状态。
- **英文 README gate**：新增 `en-project` profile，扩充英文母版并纳入总验证器。
- **Graphify 显式工具**：项目内新增 doctor/build/status/verify 命令，保持无自动 Hook。
- **Codex Skill 规则** [references/codex-project-skills.md](../references/codex-project-skills.md)：明确 AGENTS/Skill 分层、单一真值源、渐进加载和老项目 opt-in 边界。
- **共享基础设施优先规则** [references/shared-infrastructure-rules.md](../references/shared-infrastructure-rules.md)：新项目默认复用已有 PostgreSQL / Redis；只有共享服务不可用或明确要求隔离时，才启用独立容器 fallback。
- **公开仓库派生工作流** [references/workflow-open-source-fork.md](../references/workflow-open-source-fork.md)：下载/克隆/复制公开仓库到新项目名并产品化升级时，强制使用开源 README 母版、默认中文根 README、完整英文 README、顶部介绍图和双语图片资产。
- **开源 README 校验** [scripts/check-open-source-readme.sh](../scripts/check-open-source-readme.sh)：检测 `Original README follows`、缺失 social preview、缺失 `zh-CN/en` 图片引用、英文 README 过短等问题。

### 改造

- `state-model.md`：初始化状态链升级为 scaffold → agent readiness → assets → visual acceptance → validation。
- `check-project-baseline.sh`：只负责结构基线，严格要求 README、AGENTS、CLAUDE、LICENSE、assets、docs，输出 `baseline_done/failed`。
- 删除模板 `.claude/settings.json`，不再在 Edit/Write 后自动触发全量 graphify。
- 删除全局 MCP 自动安装路径；Codebase Memory 仅保留项目内显式包装器。
- `SKILL.md` 精简至 46 行；后端实现与审查职责拆分。
- `SKILL.md`：新增 `open-source-fork` 路由，避免把“公开仓库复制到新项目并产品化升级”误判为普通老项目非侵入升级。
- `assets/templates/omni-platform/docker-compose.yml`：PostgreSQL / Redis 改为 `standalone-infra` profile，默认应用容器连接共享基础设施。
- `assets/templates/omni-platform/.env.example`：默认改为 `127.0.0.1:5432` 与 `127.0.0.1:6379`；新增 `.env.standalone.example` 作为无共享基础设施时的 fallback。
- `scripts/check-project-baseline.sh`：新增 `--open-source` flag，可组合 `--existing --open-source` 阻断公开 README 交付缺口。
- `references/readme-rules.md`：明确公开 fork 不得用短前言 + `Original README follows` 代替母版重写。

## 0.3.0

资产强制校验版本。修复 adaishu-site-platform 实战暴露的"scaffold 误报为初始化完成"问题。

### 新增

- **状态机** [references/state-model.md](../references/state-model.md)：scaffold_done < asset_done < validation_done < initialization_done
- **完成报告模板** [references/completion-report-template.md](../references/completion-report-template.md)：禁止"完成"措辞滥用
- **资产登记** [scripts/register-asset.sh](../scripts/register-asset.sh) + [assets/templates/omni-platform/assets/asset-manifest.json](../assets/templates/omni-platform/assets/asset-manifest.json)
- **资产校验** [scripts/verify-assets.sh](../scripts/verify-assets.sh)：B+C+D+E+F 五道校验（生成检查、hash 一致、模板黑名单、README↔manifest 双向一致、孤儿图）
- **模板图 hash 注册表** [governance/template-image-hashes.json](template-image-hashes.json)：7 条模板图 sha256，sync-omni-template.sh 自动刷新

### 改造

- `scripts/create-platform-project.sh`:
  - 派生后**删除母版自带 PNG**（强制 image_gen 重新生成）
  - 落 `.asset-todo.json` 待办清单（7 张图）
  - 注入项目专属 asset-manifest.json（占位符替换）
  - 输出 `STATE=scaffold_done` + 显式 WARN "scaffold 完成 ≠ 初始化完成"
- `scripts/check-project-baseline.sh`:
  - 集成 verify-assets.sh（strict 模式必跑，existing 模式降级为 WARN）
  - 末尾输出 `STATE=validation_done` 或 `STATE=validation_failed`
- `scripts/sync-omni-template.sh`:
  - sync 后自动重算 `governance/template-image-hashes.json`
- `SKILL.md` (0.2.0 → 0.3.0):
  - 加 **State Model** 段（硬约束）
  - 加 **Reporting Gate** 段（强制按模板回复）
  - 加 register-asset 调用要求
- `references/workflow-new-project.md`：
  - 拆 A-scaffold / B-asset / C-readme / D-validation / E-report 五阶段
  - 加 Stop Conditions 表格（任一触发禁止进入下一阶段）
- `references/assets-rules.md`：
  - Image Generation Gate 升级为硬规则（5 条）
- `references/INDEX.md`：
  - 新增 "State & Reporting" 段

### 真机回归（8 场景全过）

1. ✅ scaffold → STATE=scaffold_done，PNG 已删除，manifest+todo 就位
2. ✅ 未生成图 verify → 7 张全 FAIL B + STATE=asset_failed
3. ✅ 拿模板图蒙混 → FAIL D 占位图复用（hash 命中黑名单）
4. ✅ 生成 7 张项目专属图 + 注册 → STATE=asset_done
5. ✅ 完整 baseline → STATE=validation_done
6. ✅ extra bucket 孤儿图 → 静默（按设计）
7. ✅ README typo 引用未登记图 → FAIL E
8. ✅ existing 模式无 manifest → WARN 降级，不卡死

## 0.2.0

生产级硬化版本。覆盖 14 项 P0/P1 修复，详见 [RISKS.md](RISKS.md) 的 Closed Risks 段。

- **模板清理**：清除母版所有 `/Users/qierkang/...` 绝对路径、`star-billiards-platform` / `报销台账` 业务残留
- **graphify hook**：改为 `${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel || pwd)}`，不再写死绝对路径，且在无 python3 环境下静默退化
- **create 脚本**：
  - 新增 `<display-name>` `<chinese-name>` 可选参数（避免把 `Omni Platform` 压成 kebab-case）
  - 新增 `omni_platform` 下划线替换（解决多项目共享同一 PostgreSQL 数据库名）
  - rsync + perl 跳过 `pnpm-lock.yaml / yarn.lock / package-lock.json` 以及更多二进制后缀
  - 派生后重写 `VERSION.md` 与 `graphify-out/GRAPH_REPORT.md` 占位
  - 增加 slug 合法性校验（lowercase kebab-case）
- **upgrade 脚本**：
  - 必跑 `inspect-project.sh`，按 Node/Java/Go/Python/Rust 生成差异化 AGENTS.md
  - 默认不再创建 `assets/platform/*` 与 `docs/*`，需显式 `--with-assets` / `--with-platform-docs`
  - `.gitignore` 感知（`git check-ignore`），ignored 路径跳过
  - 已存在 `.claude/CLAUDE.md` 时不再写根 `CLAUDE.md`
  - 新增 `--dry-run`
- **baseline 脚本**：
  - 修 `find | head` 的 SIGPIPE 兼容性问题
  - 增加"模板源残留"扫描（绝对路径 + 业务名）
- **sync 脚本**：来源结构校验，缺三件套时拒绝 `--delete`；记录到 CHANGELOG
- **SKILL.md**：削到 32 行，规则下沉，新增 `references/INDEX.md`
- **新增 references/workflow-hybrid.md**：补齐基座派生路径
- **examples/snapshot-demo-platform.md**：派生 demo-platform 的真机回归证据
- **governance/RISKS.md**：登记 Open Risks 与 Closed Risks

## 0.1.0-alpha

- Created `platform-project-skill`.
- Added dual workflow for new platform projects and existing project AI upgrades.
- Bundled `omni-platform` as the official mother template.
- Added architecture assets, references, scripts, examples, and governance files.
- Fixed new-project creation after real test:
  - root remains `<base>-platform`
  - subprojects become `<base>-front / <base>-mobile / <base>-server`
  - assets subfolders are renamed with the same base
  - platform overview and design baseline image files are renamed with the project slug
  - root-level `screenshots/` is excluded, but `assets/*/screenshots/` is preserved
  - baseline checker now verifies README image paths exist
- Fixed existing-project validation after testing `reimburseflow`:
  - added `--existing` mode to avoid failing on pre-existing `node_modules`, `dist`, or `.DS_Store`
  - accepted `.claude/CLAUDE.md` as a valid Claude handoff file
  - upgraded existing-project script to create `assets/README.md`
  - upgraded existing-project report with project type, detected stack, and scanned scope

## 2026-09-28 — 0.9.0 本地升级安全与能力去重

- 采用先计划、显式应用、逐文件指纹与恢复回执，源验证前置；不将旧项目建议性基线通过当升级完成。
- 完整 Skills 迁移改为显式选项，未知定制阻断；普通文档升级不虚增能力版本。
- 防漂移范围门禁复用现有 karpathy-guidelines/project-verification，不新增重叠 Skill。
- 按用户最新取舍不内置 Alembic、不新增数据库 Skill、不自动连库；迁移协作规范归既有后端/验收能力。
- 新行为、验证和限制见 references/upgrade-safety.md 与 docs/测试与验收/，当前未发布。
