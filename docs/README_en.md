# Platform Project Skill — English Documentation

> 0.9.0 本地安全更新：升级、Spec Kit 和母版同步命令默认只计划；应用必须加 `--apply`（建议绑定 `--expect-plan`，母版同步必填）。本文较早的行为说明以[简体中文 README](../README.md)和[升级安全契约](../references/upgrade-safety.md)为准；会明确更新治理文件，并非永不修改已有文件。

<!-- Keywords: platform project scaffold, Codex skills, Claude Code, AI agent, UI UX profiles, Ant Design, GSAP, data product UX -->

<div align="center">
  <img src="../assets/social-preview.png" alt="Platform Project Skill social preview" width="100%" />
  <br />
  <em>A SKILL.md-format AI agent skill that scaffolds platform projects and upgrades legacy codebases for AI-assisted development.</em>
</div>

<div align="center">

[简体中文](../README.md) · [繁體中文](./README_zh-tw.md) · **English** · [Quick Start](#quick-start) · [FAQ](#faq)

</div>

---

## Overview · 项目概述

`platform-project-skill` is a `SKILL.md`-format skill package for AI agents (Claude Code, Codex, Cursor, OpenClaw). It covers two workflows:

- **New project**: Copies from the bundled omni-platform template and generates the complete scaffold. The Codex layer includes eight baseline Skills, deterministic UI Profiles, pinned vendor provenance, project-safe Handoff, data-product UX, and a frontend experience evidence gate.
- **Existing project**: Non-invasively adds an AI handoff layer (`AGENTS.md`, `CLAUDE.md`, `START-HERE.md`) to any codebase, without touching business code, directory structure, or tech stack.

![Platform Project Skill workflow overview](../assets/architecture/en/platform-project-skill-workflow.png)

### Why SKILL.md?

The `SKILL.md` format lets AI agents discover and invoke this skill directly from natural language. You don't run a CLI command — you tell your AI agent what you need:

```
Initialize a platform project: path/to/SKILL.md
```

The agent reads `SKILL.md`, picks the right route (`new` / `existing` / `partial`), and executes the correct scripts automatically.

---

## Quick Start · 快速开始

### Install

```bash
# For Codex users
cp -r platform-project-skill ~/.codex/codex-workspace/ai-workspace/skills/

# For OpenClaw users
cp -r platform-project-skill ~/.openclaw/skills/
```

### Scaffold a New Project

Tell your AI agent:

```
Initialize a platform project at /path/to/parent
Skill: ~/.codex/codex-workspace/ai-workspace/skills/platform-project-skill/SKILL.md
```

Or run the script directly:

```bash
scripts/create-platform-project.sh my-platform /path/to/parent "My Platform" "我的平台"
```

**What the generated project includes:**

## Directory Structure · 生成目录

```text
my-platform/
├── README.md              ← Pre-filled with project name, author, version
├── AGENTS.md              ← AI agent handoff instructions
├── CLAUDE.md              ← Claude Code configuration
├── START-HERE.md          ← First-time navigation guide
├── docker-compose.yml     ← Multi-service orchestration
├── assets/
│   └── platform/architecture/    ← Architecture diagram directory
├── docs/
│   ├── 正式需求文档/              ← Current requirements and scope
│   ├── 架构与设计/                ← Architecture, APIs, configuration, UI
│   ├── 部署与运维/                ← Deployment, releases, operations
│   ├── 测试与验收/                ← Tests, reviews, acceptance evidence
│   ├── 方案与交接/                ← Plans, governance, handoffs
│   ├── 历史归档/                  ← Superseded and read-only material
│   └── 维护脚本/                  ← Documentation maintenance tools
├── my-platform-front/            ← Frontend project (React + Vite)
├── my-platform-server/           ← Backend project (with Docker)
├── my-platform-mobile/           ← Mobile project
├── scripts/                      ← doctor / dev-summary utilities
└── graphify-out/GRAPH_REPORT.md  ← AI-readable codebase knowledge graph baseline
```

### Upgrade an Existing Project

```bash
# Conservative mode: only adds AGENTS.md, CLAUDE.md, START-HERE.md, upgrade report
scripts/upgrade-existing-project.sh /path/to/existing-project

# Preview all changes without writing files
scripts/upgrade-existing-project.sh /path/to/existing-project --dry-run

# Also create assets/ platform directory
scripts/upgrade-existing-project.sh /path/to/existing-project --with-assets

# Also create docs/ standard structure
scripts/upgrade-existing-project.sh /path/to/existing-project --with-platform-docs
```

**What the upgrade adds (and what it never touches):**

| Added by upgrade | Never touched |
|---|---|
| `AGENTS.md` | Source code |
| `CLAUDE.md` | Existing directory structure |
| `START-HERE.md` | Tech stack / frameworks |
| `docs/方案与交接/AI治理记录/upgrade-report.md` | Config files, `.gitignore` |

---

## Features · 核心特色

### Workflow: Dual-Path Routing

One skill covers both workflows. The agent auto-detects the route:

| Trigger | Route | Core Script |
|---|---|---|
| "initialize platform project" | `new` | `scripts/create-platform-project.sh` |
| "upgrade legacy project for AI" | `existing` | `scripts/upgrade-existing-project.sh` |
| "only fix README / add assets" | `partial` | Per-rule file in `references/` |
| Not sure which route | Scan first | `scripts/inspect-project.sh` |

![New project scaffolding flow](../assets/architecture/en/new-project-flow.png)

![Existing project AI upgrade flow](../assets/architecture/en/existing-project-upgrade-flow.png)

## Comparison

| Approach | Agent-native | Non-invasive legacy upgrade | Deterministic UI Profiles | UX evidence gate |
|---|:---:|:---:|:---:|:---:|
| **Platform Project Skill** | Yes | Yes | Eight Profiles | Yes |
| Generic template generator | No | No | No | No |
| GitHub Template | No | No | Depends on template | No |
| Rebuild from agent memory | Unstable | Risky | No conflict gate | No |

## UI Profiles and Frontend Experience

Generated projects include eight baseline project Skills and deterministic UI routing based on surface, stack, motion level, delivery phase, and artifact type. HTML prototypes, wireframes, and design-system previews use an isolated Baoyu Design adaptation; production implementation remains on the real project stack. Other reviewed local adaptations cover Ant Design, GSAP Skills, Taste Skill, UI UX Pro Max, Impeccable, and Handoff.

Ant Design and GSAP dependencies remain opt-in. Handoff output stays under docs/方案与交接/交接记录. Impeccable provider hooks and Headroom integration are excluded. Real UI delivery requires an observed build plus desktop/mobile, state, accessibility, responsiveness, data, and motion evidence before frontend_experience_done.

### Upstream Sources

| Capability | Repository | Safe local role |
|---|---|---|
| Ant Design | [github.com/ant-design/ant-design](https://github.com/ant-design/ant-design) | Opt-in React enterprise components and theming |
| GSAP Skills | [github.com/greensock/gsap-skills](https://github.com/greensock/gsap-skills) | Rich and advanced motion with lifecycle and reduced-motion rules |
| Taste Skill | [github.com/Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill) | Stable visual-direction concepts |
| UI UX Pro Max | [github.com/nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) | Design tokens, states, accessibility, and responsive system rules |
| Impeccable | [github.com/pbakaus/impeccable](https://github.com/pbakaus/impeccable) | Post-implementation polish with provider hooks removed |
| Handoff | [github.com/mattpocock/skills/tree/main/skills/productivity/handoff](https://github.com/mattpocock/skills/tree/main/skills/productivity/handoff) | Repository-local handoffs under docs/方案与交接/交接记录 |
| Baoyu Design | [github.com/JimLiu/baoyu-design](https://github.com/JimLiu/baoyu-design) | Isolated high-fidelity HTML prototypes and design-system previews under docs/架构与设计/原型 |

The generated project pins source commits, licenses, local SHA256 checksums, and adaptation notes in .agents/vendor-skills.lock.json. It also preserves third-party attribution in .agents/VENDOR-NOTICES.md. No upstream installer, automatic update, global MCP registration, proxy, or provider hook runs during initialization.

## Modules · 功能模块

- **New project scaffolding**: copy from the bundled `omni-platform` template, replace naming, and create a full platform baseline.
- **Existing-project upgrade**: add AI handoff files and an upgrade report without touching business code or build tooling.
- **Open-source fork productization**: enforce the canonical Simplified Chinese README structure, social preview, Chinese images, and attribution checks for copied public repositories.
- **Shared infrastructure first**: generated projects reuse existing PostgreSQL / Redis by default; standalone containers are only a fallback through the `standalone-infra` profile.
- **Asset validation**: register every generated README image and verify README ↔ manifest consistency.
- **Two-tier image contract**: five Simplified Chinese project cognition images are mandatory for the root README; front, mobile, and server UI/module images remain optional and Chinese-only by default.
- **Graphify handoff**: generate or preserve `graphify-out/GRAPH_REPORT.md` for architecture navigation.

## Tech Stack · 技术栈

| Layer | Technology or asset | Purpose |
|---|---|---|
| Skill entry | `SKILL.md` | Route selection and hard constraints |
| References | `references/*.md` | Progressive-disclosure workflow and rule files |
| Scripts | Bash | Inspect, create, upgrade, validate, register assets |
| Template | `assets/templates/omni-platform/` | Offline new-project mother template |
| Visual assets | `image_gen` outputs | README architecture, design, and flow images |
| Validation | `validate-platform-project.sh` | Orchestrate Agent, asset, structure, README, and Compose gates |

## Architecture · 系统架构

### Non-Invasive Principle

The existing-project upgrade never modifies files that already exist. It only adds the AI handoff layer on top of whatever structure is already there.

## Validation · 开发与验证

Every delivery must pass a gate before the agent can report completion:

```bash
# 1. Script syntax check
for f in scripts/*.sh; do bash -n "$f" && echo "ok: $f"; done

# 2. README completeness check
python3 scripts/readme-gate.py --readme README.md

# 3. Full platform validation
scripts/validate-platform-project.sh /path/to/project
```

State model: `scaffold_done → agent_ready_done → style_preview_done → style_direction_done → asset_done → visual_acceptance_done → validation_done → initialization_done`
The agent cannot use the word "done" until `STATE=initialization_done`.

## Development Guide · 开发指南

- Add reusable procedural rules to `references/` instead of bloating `SKILL.md`.
- Add deterministic checks to `scripts/` when a failure can be detected mechanically.
- Preserve the non-invasive default for existing projects; use dedicated routes for public fork productization.
- Route scene planning through `references/image-orchestration.md`, show five low-cost previews, wait for user selection, and record `assets/style-direction.md` before formal rendering.
- Register every formal image and saved prompt through `scripts/register-asset.sh`.

---

## Commands · Command Reference

![Platform Project Skill resource map](../assets/architecture/en/skill-resource-map.png)

| Command | Description |
|---|---|
| `scripts/inspect-project.sh <path>` | Scan project state, output gap report, recommend route |
| `scripts/create-platform-project.sh <slug> <parent> [name] [cn]` | Create new platform project from `omni-platform` template |
| `scripts/upgrade-existing-project.sh <path> [flags]` | Non-invasively upgrade existing project |
| `scripts/verify-assets.sh <path>` | Validate asset registry, detect orphan/missing images |
| `scripts/record-visual-acceptance.py <project> <image> ...` | Record reviewer, checks, timestamp, and current image hash |
| `scripts/verify-visual-acceptance.py <project>` | Require current human acceptance evidence for all generated images |
| `scripts/check-project-baseline.sh [--existing] <path>` | Structural baseline; emits `baseline_done/failed` |
| `scripts/validate-platform-project.sh <path>` | Total new-project gate; exclusively emits `validation_done/failed` |
| `scripts/run-derived-regression.sh [--full]` | Derive and test a real project; full mode installs and builds all packages |
| `scripts/register-asset.sh <project> <image-path> <prompt-path>` | Register a formal image and its saved style-direction-aware prompt |
| `scripts/add-star-history.sh <project> <owner>/<repo>` | Add verified Star History links after the first public push for the required second commit |
| `scripts/sync-omni-template.sh` | Sync the bundled `omni-platform` template to latest |

---

## Compatibility

| Agent | Supported | Install Path |
|---|---|---|
| Claude Code | ✅ | `~/.codex/codex-workspace/ai-workspace/skills/` |
| Codex CLI | ✅ | `~/.codex/codex-workspace/ai-workspace/skills/` |
| Cursor | ✅ | Cursor skills directory |
| OpenClaw | ✅ | `~/.openclaw/skills/` |
| Windsurf | ✅ | Windsurf skills directory |

Requirements: Bash 3.2+ (the macOS built-in Bash satisfies this). Optional: `image_gen` for generating final architecture diagrams.

## Project Status · 项目状态

| Item | Status |
|---|---|
| Current version | `0.6.0` |
| New project route | Production-usable with asset/state gates |
| Existing project route | Conservative and non-invasive |
| Open-source fork route | Added as an explicit route for productized public repository copies |
| Validation | Unified total validator plus full derived-project CI regression |

---

## FAQ

**Does the upgrade touch my business code?**  
By default the command only plans. Explicit application preserves business source, but can append governance rules and update known-managed files. See the current safety contract; use --with-agent-skills for complete Skill migration.

**Can I use Mermaid or SVG instead of `image_gen` for diagrams?**  
For draft discussion: yes. For README display images: no. First complete style previews and user-confirmed `style-direction.md`; final `.png` files are rendered with Codex-native `imagegen` and registered with their saved prompts. The gates reject previews used as formal assets.

**What agents can use this skill?**  
Any agent that supports the `SKILL.md` format: Claude Code, Codex, Cursor, OpenClaw, Windsurf. Copy the skill directory to the agent's skills path and restart.

**How do I know when a project is fully initialized?**  
The state model is `scaffold_done → agent_ready_done → style_preview_done → style_direction_done → asset_done → visual_acceptance_done → validation_done → initialization_done`. The agent must not report completion until `STATE=initialization_done`. Run the generated project's Agent gates, complete style selection and formal visual acceptance, then run the total validator.

---

## Contributing

Issues and PRs are welcome! See the [main README](../README.md#参与贡献) for contribution guidelines.

## Version · 版本说明

| Version | Notes |
|---|---|
| `0.6.0` | Added isolated Baoyu HTML prototyping, scene-aware image orchestration, five low-cost style previews, and user-confirmed visual-direction gates |
| `0.5.0` | Added deterministic UI Profiles, safe external Skill adaptations, data-product UX, vendor provenance, and frontend experience evidence gates |
| `0.4.0` | Added safe MCP boundaries, six manifest-backed Skills, bilingual cognition assets, hash-bound visual acceptance, locale-aware README gates, explicit graphify tooling, and full derived regression |
| `0.3.0` | Added asset manifest, image-generation gates, state model, and completion reporting rules |
| `0.2.0` | Hardened template sync, existing-project upgrade, and baseline validation |
| `0.1.0-alpha` | Initial dual workflow for new projects and existing project AI handoff |

---

## Acknowledgements

Platform Project Skill builds on the wider Claude Code, Codex CLI, graphify, Agent Skills, codebase-memory-mcp, and open-source UI engineering ecosystem. The exact UI and workflow sources integrated by version 0.6.0 are listed in the Upstream Sources section and the generated vendor lock.

## Star History

If this project helps your team create safer and more capable AI-ready projects, consider starring [github.com/qierkang/platform-project-skill](https://github.com/qierkang/platform-project-skill).

<a href="https://www.star-history.com/?type=date&repos=qierkang%2Fplatform-project-skill">
  <img alt="Star History Chart" src="https://api.star-history.com/chart?repos=qierkang/platform-project-skill&type=date&legend=top-left" />
</a>

## Author

- Email: xyqierkang@gmail.com
- GitHub: [github.com/qierkang](https://github.com/qierkang)

## License

MIT License © 2026 [qierkang](https://github.com/qierkang)
