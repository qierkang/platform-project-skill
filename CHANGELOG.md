# Changelog

本项目所有重要变更记录于此。格式遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)，版本号遵循 [语义化版本](https://semver.org/lang/zh-CN/)。

All notable changes to this project are documented here. Format based on [Keep a Changelog](https://keepachangelog.com/), versioning follows [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Changed
- Generated Skill manifests now use schema v3 with stamped `platform-project-skill` version provenance and `project-local-only` automatic routing. Global fallback is rejected, explicit user-selected global Skills remain allowed, and derived regression verifies the project with an empty temporary `HOME`.

## [0.6.0] - 2026-08-10

### Added
- Pinned, project-local Baoyu Design adaptation for high-fidelity HTML prototypes, wireframes, interaction explorations, and design-system previews.
- Deterministic `artifact` routing that isolates prototype/design-system work from production implementation, motion, polish, and raster workflows.
- Baoyu-informed image orchestration router for Cover, Infographic, optional XHS cards, optional Comics, and saved-prompt Image Gen execution.
- Five-candidate low-cost style preview gate, explicit user-selection/skip evidence, project-level `style-direction.md`, and two machine-readable states.
- Preview registration, diversity, prompt, 16:9, dark-neon cap, formal-asset isolation, and derived-project regression checks.

### Changed
- UI Profile selection now uses surface, stack, motion, phase, and artifact; approved HTML prototypes hand off to a separate production implementation route.
- Initialization now requires `style_preview_done` and `style_direction_done` before formal asset registration.
- Template prompts inherit project visual direction instead of hardcoding a white background and blue/green/orange palette.

## [0.5.0] - 2026-07-22

### Added
- 8-Skill baseline: adds project-safe Handoff and deterministic UI experience orchestration.
- Seven deterministic UI Profiles for React enterprise/data, framework-neutral data, premium visual, mobile, GSAP motion, advanced GSAP motion, and post-build polish composition.
- Project-local adaptations for Ant Design, GSAP Skills, Taste Skill, UI UX Pro Max, Impeccable, and Matt Pocock Handoff.
- Vendor provenance lock with fixed commits, licenses, local checksums, notices, adaptation notes, and explicit no-install/no-hook/no-global-MCP policy.
- data-product-ux Skill covering dashboards, tables, filters, charts, bulk actions, freshness, permissions, long tasks, and large datasets.
- Frontend experience evidence contract, human checklist, contract gate, and full frontend_experience_done verifier.
- Deterministic Profile selector driven by surface, stack, motion, and phase.

### Changed
- Agent Skill manifest upgraded to schema v2 with baseline, Profile, conflict, selection, and vendor-lock contracts.
- Total project validation now verifies all Profiles and the frontend experience contract.
- Ant Design and GSAP dependencies remain opt-in; initialization does not modify package dependencies.
- Impeccable is review-only with provider hooks and root-document overwrite behavior removed.
- Handoff output is restricted to docs/handoffs; system temporary output is forbidden.
- Headroom integration is explicitly excluded.
- Root and generated-project READMEs now explain the full UI/UX capability chain, dynamic routing, upstream GitHub sources, safe adaptations, and frontend evidence workflow.

### Fixed
- Refreshed the bundled template dependency baseline to patched Fastify, `fast-uri`, `find-my-way`, and PostCSS releases so the committed lockfile passes the high-severity audit gate.


## [0.4.0] - 2026-07-22

### Added
- Codex 项目级 Skill 基线：新项目生成 `.agents/skills/manifest.json` 与 6 个开发、审查和验证 Skill
- 分层 Agent 规则：front、mobile、server 各自生成局部 `AGENTS.md`
- `agents/openai.yaml`：为每个项目 Skill 提供 Codex 展示元数据和默认调用提示
- `pnpm verify:agents` 校验所有已发现 Skill；`pnpm verify:agents:baseline` 只校验 manifest 初始化集合
- 双语 README 架构图资产：从 GitHub v0.3.0 恢复 4 张原始中文图，并保留 4 张英文图，按 `assets/architecture/{zh-CN,en}/` 分区登记
- 新项目双语图片契约：5类项目认知图均生成 `zh-CN` 与 `en` 两套，共10张，作为根中英文 README 必需项；front/mobile/server UI 与模块图改为按需项
- 项目概述英文 TL;DR 下方新增 Star 引导文案
- 多语言文档：英文 `docs/README_en.md`、繁体中文 `docs/README_zh-tw.md`，支持国际用户与英文 SEO
- GitHub Actions CI 工作流：真实派生、负向门禁、MCP 边界、双 Compose、依赖安装与三端构建回归
- Skill 内置 `readme-gate.py` 与 `validate-platform-project.sh`，由总验证器独占 `validation_done/failed`
- 图片人工验收清单、逐图留证脚本与 `visual_acceptance_done/failed` 门禁
- 英文 README 专用 `en-project` gate、完整英文母版及子项目按需图片双语提示词
- 项目内显式 graphify doctor/build/status/verify 命令，不引入自动 Hook
- `LICENSE`（MIT）写入 skill 根目录与 `omni-platform` 母版，新项目自动继承
- `CONTRIBUTING.md` 贡献指南（中英双语）
- GitHub Issue 模板：`bug_report.yml` + `feature_request.yml`
- README 首屏英文标语前置 + keyword meta，新增"与同类方案对比"表格和"参与贡献"章节
- README 徽章新增 CI 状态与 GitHub Stars 动态徽章

### Changed
- 初始化状态机升级为 `scaffold_done → agent_ready_done → asset_done → visual_acceptance_done → validation_done → initialization_done`
- 新项目严格基线强制校验根/子项目 AGENTS、CLAUDE 和 `.agents/skills`
- `check-project-baseline.sh`：新增 LICENSE 检查，新项目缺失判 FAIL，老项目判 WARN
- 移除全局 MCP 自动安装/注册/索引，只保留项目内显式、安全、无常驻进程的 Codebase Memory 包装器
- 移除 Edit/Write 后自动全量 graphify 的 Hook；graphify 改为按需显式运行
- `focused-change` 统一为 `karpathy-guidelines`；从 `backend-development` 拆出独立 `backend-code-review`
- `SKILL.md` 精简为路由、硬约束和完成门禁，详细规则继续下沉到 `references/`
- README 首屏改为英文标语前置，提升 GitHub 搜索可见性

## [0.3.0] - 2026-06-25

### Added
- 双路径工作流：新项目初始化（`new`）与老项目 AI 升级（`existing`）统一覆盖
- 资产注册校验：`register-asset.sh` + `verify-assets.sh`，检测孤儿图
- README gate 集成到完成门禁，`STATE=initialization_done` 才允许报告完成

## [0.2.0] - 2026-06

### Added
- 老项目升级脚本 `upgrade-existing-project.sh`，落地非侵入式（non-invasive）原则
- `.gitignore`-aware 与语言感知的升级逻辑

## [0.1.0] - 2026-06

### Added
- 新项目初始化脚本 `create-platform-project.sh`
- `omni-platform` 母版内置，离线可用

[Unreleased]: https://github.com/qierkang/platform-project-skill/compare/v0.6.0...HEAD
[0.6.0]: https://github.com/qierkang/platform-project-skill/compare/v0.5.0...v0.6.0
[0.5.0]: https://github.com/qierkang/platform-project-skill/releases/tag/v0.5.0
[0.4.0]: https://github.com/qierkang/platform-project-skill/releases/tag/v0.4.0
[0.3.0]: https://github.com/qierkang/platform-project-skill/releases/tag/v0.3.0
[0.2.0]: https://github.com/qierkang/platform-project-skill/releases/tag/v0.2.0
[0.1.0]: https://github.com/qierkang/platform-project-skill/releases/tag/v0.1.0
