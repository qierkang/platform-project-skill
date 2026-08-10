# Omni Platform

<div align="center">
  <strong>Reusable platform baseline with split clients, explicit validation, Docker orchestration, and bilingual project cognition assets.</strong>
</div>

<div align="center">

[简体中文](../README.md) · **English**

</div>

## Overview

`Omni Platform` is a reusable starting point for admin, mobile, and server applications. It standardizes repository ownership, AI-agent instructions, documentation, visual evidence, local deployment, and validation without inventing business-domain behavior.

The default root README is Simplified Chinese. This document is the English project entry and references the matching English cognition images.

## Project Cognition Images

![Project hero](../assets/platform/cognition/en/omni-platform-project-hero.png)

![Business collaboration flow](../assets/platform/cognition/en/omni-platform-business-collaboration-flow.png)

![System architecture](../assets/platform/cognition/en/omni-platform-system-architecture.png)

![Ticket status flow](../assets/platform/cognition/en/omni-platform-ticket-status-flow.png)

![Deployment and integration topology](../assets/platform/cognition/en/omni-platform-deployment-integration-topology.png)

Admin, mobile, and server UI or module images are optional. Generate them only when the corresponding subproject has a real visual surface or stable module boundary, register them in `asset-manifest.json`, complete visual acceptance, and then reference them from that subproject README.

Before formal assets, create five low-cost `16:9` hero previews from identical project facts, display them, and wait for user selection. Record the one-time confirmation in `assets/style-direction.md`. Preview files stay under `assets/style-previews/` and never enter the formal manifest, README, or visual acceptance. Cover planning governs hero/social images; Infographic planning governs architecture and flows; Codex-native `imagegen` renders the final bitmaps.

## Core Features

- Separate admin, mobile, and server packages with local ownership instructions.
- Project-local Codex Skills for implementation, review, verification, and focused changes.
- Eight baseline Skills plus deterministic UI Profiles for enterprise data, premium visual, mobile, GSAP motion, and post-build polish.
- Pinned project-local adaptations for Ant Design, Taste, UI UX Pro Max, GSAP, Impeccable, and Handoff without upstream installers or hooks.
- A data-product UX Skill and a frontend experience evidence gate for real page delivery.
- Shared PostgreSQL and Redis by default, with an explicit standalone fallback.
- Five bilingual project cognition image types with manifest and human-acceptance gates.
- A single total validator that owns the final validation state.
- No automatic global MCP installation, background indexing, or graphify edit hook.

### Upstream Sources

| Capability | Repository | Safe local role |
|---|---|---|
| Ant Design | [github.com/ant-design/ant-design](https://github.com/ant-design/ant-design) | Opt-in React enterprise components and theming |
| GSAP Skills | [github.com/greensock/gsap-skills](https://github.com/greensock/gsap-skills) | Rich and advanced motion with lifecycle and reduced-motion rules |
| Taste Skill | [github.com/Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill) | Stable visual-direction concepts |
| UI UX Pro Max | [github.com/nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) | Design tokens, states, accessibility, and responsive system rules |
| Impeccable | [github.com/pbakaus/impeccable](https://github.com/pbakaus/impeccable) | Post-implementation polish with provider hooks removed |
| Handoff | [github.com/mattpocock/skills/tree/main/skills/productivity/handoff](https://github.com/mattpocock/skills/tree/main/skills/productivity/handoff) | Repository-local handoffs under docs/handoffs |

The generated project pins source commits, licenses, local SHA256 checksums, and adaptation notes in .agents/vendor-skills.lock.json. It also preserves third-party attribution in .agents/VENDOR-NOTICES.md. No upstream installer, automatic update, global MCP registration, proxy, or provider hook runs during initialization.

## Project Status

- Stage: reusable platform template.
- Supported environments: local and development.
- Production deployment: requires project-specific security, observability, backup, and capacity review.
- Visual delivery: required images must pass both machine validation and recorded human acceptance.

## Modules

### Admin Application

`omni-platform-front/` is the React and Vite administration surface for dashboards, configuration, operations, permissions, and future business workspaces.

### Mobile Application

`omni-platform-mobile/` is the React and Vite mobile web surface for lightweight workflows, messages, approvals, queries, and user-facing tasks.

### Server Application

`omni-platform-server/` is the Fastify and TypeScript API service. It provides health and metadata endpoints and leaves clear extension points for authentication, persistence, caching, and business modules.

## Tech Stack

| Layer | Technology |
|---|---|
| Admin and mobile | React, Vite, TypeScript |
| Server | Fastify, TypeScript |
| Workspace | pnpm |
| Deployment | Docker Compose |
| Shared infrastructure | PostgreSQL and Redis |
| Agent rules | AGENTS.md and project-local Skills |

## Architecture

Admin and mobile clients call the server API. The server owns application boundaries and connects to shared PostgreSQL and Redis by default. Docker Compose coordinates the three application services; the `standalone-infra` profile provides isolated infrastructure only when shared services are unavailable or explicit isolation is required.

## Project Structure

```text
.
├── .agents/skills/
├── assets/
├── docs/
├── omni-platform-front/
├── omni-platform-mobile/
├── omni-platform-server/
├── scripts/
├── docker-compose.yml
├── AGENTS.md
├── CLAUDE.md
└── README.md
```

## Quick Start

```bash
pnpm install:all
docker compose up -d --build
```

Default endpoints:

- Admin: `http://127.0.0.1:7061`
- Mobile: `http://127.0.0.1:7062`
- API: `http://127.0.0.1:7060`

If shared PostgreSQL or Redis is unavailable:

```bash
cp .env.standalone.example .env
docker compose --profile standalone-infra up -d --build
```

## Development Guide

- Read the root and package-level `AGENTS.md` before editing.
- Load only the project Skill that matches the task.
- Before UI work, select surface, stack, motion, phase, and artifact through scripts/util-select-agent-profiles.sh. HTML prototypes use the isolated Baoyu Design Profile; production implementation uses the existing application Profile.
- Keep changes within the owning package and preserve unrelated worktree changes.
- Require `style_preview_done` and `style_direction_done`, then generate required cognition images from saved prompts with Codex-native `imagegen`; do not substitute Mermaid, SVG, HTML, screenshots, or local image scripts.
- Treat subproject UI and module images as optional until a real documentation need exists.

## Validation

From the platform-project Skill directory, run the total validator against the generated project:

```bash
scripts/validate-platform-project.sh <project-path>
```

The gate validates the eight baseline Skills, all UI Profiles, the frontend experience contract, five style previews or explicit skip evidence, user-confirmed visual direction, registered assets, current human visual acceptance, required structure, Chinese and English README quality, and both default and standalone Docker Compose configurations.

## Version

- Template version: `1.0.0-alpha`
- Derivation source: `platform-project-skill`
- Compatibility target: Node.js 20+, pnpm 10+, modern browsers, and Docker Compose.

## License

MIT License. See [`LICENSE`](../LICENSE).

## Author

- Email: `xyqierkang@gmail.com`
- GitHub: [https://github.com/qierkang](https://github.com/qierkang)
