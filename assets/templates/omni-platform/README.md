# Omni Platform

<div align="center">
  <strong>通用平台项目初始化模板 · 多端拆分 · Docker 部署基线 · 文档与资产分层</strong>
  <br>
  <br>
  <p>用于验证平台型项目母版的新初始化规则，强调前后端与移动端分离、完整 README、统一部署入口以及架构资产落盘。</p>
  <p>适合后续继续派生中后台系统、行业解决方案或企业内部平台。</p>
</div>

第一次接手这个仓库，先看 [START-HERE.md](./START-HERE.md)。

<div align="center">

[![License](https://img.shields.io/badge/license-Internal-blue.svg)](#-许可证)
[![Version](https://img.shields.io/badge/version-1.0.0--alpha-informational.svg)](#-版本说明)
[![Status](https://img.shields.io/badge/status-初始化完成-success.svg)](#-项目状态)
[![CI](https://img.shields.io/badge/CI-manual--verified-brightgreen.svg)](#-开发与验证)

</div>

---

## 🧭 项目认知图

根 README 固定提供5类项目认知图，分别回答“项目是什么、业务怎么协同、系统怎么组成、核心对象怎么流转、系统怎么部署集成”。

正式生成前，先基于同一份项目概览生成5张低清 `16:9` 风格候选并等待用户选择；一次性确认结果写入 `assets/style-direction.md`。候选只保存在 `assets/style-previews/`，不得登记、进入本 README 或参与正式图片人工验收。项目头图采用 Cover 构图，架构/流程/状态/拓扑采用 Infographic 信息组织，最终统一由 Codex 原生 `imagegen` 渲染。

![项目头图](./assets/platform/cognition/zh-CN/omni-platform-project-hero.png)

![业务协同流程图](./assets/platform/cognition/zh-CN/omni-platform-business-collaboration-flow.png)

![系统架构图](./assets/platform/cognition/zh-CN/omni-platform-system-architecture.png)

![工单状态流转图](./assets/platform/cognition/zh-CN/omni-platform-ticket-status-flow.png)

![部署与集成拓扑图](./assets/platform/cognition/zh-CN/omni-platform-deployment-integration-topology.png)

- 必需资产目录：`./assets/platform/cognition/zh-CN/`
- 提示词留档：`./assets/prompts/project-cognition-image-prompt-zh-CN.md`
- 风格方向：`./assets/style-direction.md`（用户选择后生成）

## 📋 项目概述

`Omni Platform` 是一个面向“平台型项目初始化”的通用模板工程，用于验证新的项目初始化口径是否符合以下要求：多端拆分、README 高还原、视觉资产归档、文档分层、Docker 部署基线。

- 它做什么：提供一个能直接复制派生的新平台型项目骨架。
- 为什么做它：避免每次初始化都重新发明目录结构、部署方式和接手口径。
- 目标用户：需要频繁孵化中后台、管理平台、移动协同项目的研发团队。
- 适用场景：管理后台、行业 SaaS、企业内部运营平台、前后端分离平台工程。
- 它承担什么角色：作为平台型项目初始化模板，沉淀结构规则、部署规则和文档规则。

## 🎯 核心特色

- **多端拆分明确**：根目录直接拆成 `omni-platform-front / omni-platform-mobile / omni-platform-server`，避免把所有代码混成单体工程。
- **README 作为强制入口**：按共享知识库模板生成完整成品，并保留 `START-HERE` 作为首次接手入口。
- **资产与文档分层**：`assets/` 专门存图，`docs/` 专门存需求、设计、架构、测试、部署等文档，职责边界清晰。
- **共享基础设施优先**：根目录预置 `docker-compose.yml`，默认复用共享 PostgreSQL / Redis；只有共享服务不可用时才启用独立容器 profile。
- **适合继续二开**：当前既能做测试模板，也能继续派生真实业务平台项目。
- **根级统一命令**：已经补齐 `pnpm doctor / install:all / build / docker:up / docker:down` 这类母版级统一入口。
- **高级 UI Profile**：HTML 原型自动选择 Baoyu Design；真实实现再按页面类型选择 Ant Design、Taste、UI UX Pro Max、数据产品 UX、交互组件规范、GSAP 和安全精修能力，不把原型与生产规则同时触发。
- **体验证据门禁**：真实页面交付必须覆盖桌面/移动、数据状态、键盘焦点、减少动效、布局稳定和动效清理。

## 🤖 内置 AI 开发与高级 UI/UX 能力

本项目不是只有目录骨架。初始化时已经注入8个基础 Skill、按需组合的动态 UI Profile、外部来源锁和前端体验验收契约。Agent 会先判断页面类型、技术栈、动效等级、开发阶段和产物类型，再加载最小且兼容的能力组合。

基础 Skill 覆盖 karpathy-guidelines、前端开发与审查、后端开发与审查、项目验证、安全 Handoff 和 UI Experience Orchestrator；专项设计、数据与动效能力只在对应 Profile 中加载。

### 动态 Profile

| 页面场景 | 默认 Profile | 主要能力 |
|---|---|---|
| HTML 高保真原型、线框、设计系统预览 | ui-prototype-html | Baoyu Design 方法、交互状态、localhost 浏览器验证 |
| React 管理端、数据工作台 | ui-enterprise-react | Ant Design、设计系统、Data Product UX |
| 非 React 数据界面 | ui-data-framework-neutral | 框架中立设计系统与数据体验 |
| 官网、品牌、展示页面 | ui-visual-premium | Taste 视觉方向、UI UX Pro Max |
| H5、移动 Web | ui-mobile-premium | 移动优先布局、触控和响应式 |
| 丰富动效 | motion-gsap | GSAP 生命周期、性能和减少动效 |
| 时间线与滚动联动 | motion-gsap-advanced | Timeline、ScrollTrigger 和高级动效 |
| 页面完成后的精修 | ui-polish | Impeccable 安全审查与精修 |
| 生产 React 交互组件 | ui-interaction-components | 先复用设计系统或原生控件；按真实缺口接入 sonner、cmdk、input-otp、number-flow、embla-carousel、dnd-kit、react-day-picker、react-dropzone、TanStack Table、Floating UI |

none/micro 动效默认使用 CSS；rich/advanced 才使用 GSAP。Ant Design 只用于 React 企业端，不会强制进入移动端或其他框架。

所有 `artifact=implementation` 路由都会自动叠加 `ui-interaction-components`，原型路由不加载。该 Profile 只提供组件选型、交互配方和验收要求（见 `.agents/skills/frontend-interaction-components/SKILL.md`），不会在初始化或升级时安装依赖；日期、下拉/单选优先用既有设计系统或原生控件，确实是能力缺口时才按需安装对应库，并先检查 React/Node 兼容范围。

### 能力来源

| 能力 | GitHub 地址 | 项目内用途 |
|---|---|---|
| Ant Design | [github.com/ant-design/ant-design](https://github.com/ant-design/ant-design) | React 企业端组件与主题 |
| GSAP Skills | [github.com/greensock/gsap-skills](https://github.com/greensock/gsap-skills) | 高质量动效、React 清理和性能 |
| Taste Skill | [github.com/Leonxlnx/taste-skill](https://github.com/Leonxlnx/taste-skill) | 高级视觉方向与反模板化 |
| UI UX Pro Max | [github.com/nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) | Token、组件状态和设计系统 |
| Impeccable | [github.com/pbakaus/impeccable](https://github.com/pbakaus/impeccable) | 页面实现后的安全精修 |
| Handoff | [github.com/mattpocock/skills/tree/main/skills/productivity/handoff](https://github.com/mattpocock/skills/tree/main/skills/productivity/handoff) | docs/方案与交接/交接记录 下的阶段交接 |
| Baoyu Design | [github.com/JimLiu/baoyu-design](https://github.com/JimLiu/baoyu-design) | 隔离的高保真 HTML 原型、线框和设计系统预览 |

这些能力是经过审查的项目级安全适配，不会自动运行上游安装器、Hook、全局 MCP 或修改用户配置。来源 commit、许可证、本地 SHA256 和第三方声明分别记录在 .agents/vendor-skills.lock.json 与 .agents/VENDOR-NOTICES.md。

交互组件库 sonner、cmdk、input-otp、number-flow、embla-carousel、dnd-kit、react-day-picker、react-dropzone、TanStack Table、Floating UI 同样以固定的来源 commit 和许可证登记在 vendor lock 中，是本地编写的按需选型规范，不复制上游代码。

### 使用方式

页面开发前先选择 Profile：

    bash scripts/util-select-agent-profiles.sh --surface data --stack react --motion micro --phase plan --artifact implementation

需要 HTML 原型时：

    bash scripts/util-select-agent-profiles.sh --surface data --stack react --motion micro --phase plan --artifact prototype

实际 UI 完成后必须填写 docs/测试与验收/frontend-experience.json，并运行：

    pnpm verify:frontend-experience

只有真实构建、桌面/移动浏览器证据、完整状态、键盘焦点、响应式、减少动效、数据语义和动效清理全部通过，才能得到 STATE=frontend_experience_done。

## 👀 在线演示 / 效果预览

- 演示地址：`未配置`
- 文档地址：`仓库内 docs/`
- API 文档：`预留为 http://127.0.0.1:7060/docs`
- 视频演示：`未配置`

### 子项目视觉资产

- 根 README 的5张简体中文认知图是初始化必需项；默认不生成英文 README 或英文图片。
- 管理端、移动端和服务端的 UI 图、模块图属于按需项；只有对应子项目出现真实页面或稳定模块边界时才生成。
- 按需图生成后必须登记到 `asset-manifest.json` 的 `extra`，再由对应子项目 README 直接引用。

## 🚦 项目状态

- 当前状态：`初始化完成`
- 版本阶段：`Template Alpha`
- 维护方式：`持续迭代`
- 兼容范围：`macOS / Linux 本地开发，Docker 本地编排，Node 20+`

当前版本用于验证新的平台型项目初始化规则，本身更适合做派生母版，而不是直接原样上线生产。

## 🧩 功能模块

### 管理端模块（omni-platform-front）

- 平台首页、模块导航、状态看板
- 可承接后台管理、运营配置、权限和业务工作台
- 默认通过环境变量对接服务端 API
- 当前已具备可构建的 React + Vite 基础壳

### 移动端模块（omni-platform-mobile）

- H5 / 移动 Web 展示层骨架
- 可承接用户侧首页、消息、我的、轻业务流程
- 与管理端彻底分目录，避免相互污染
- 当前已具备可构建的 React + Vite 移动模板壳

### 服务端模块（omni-platform-server）

- 健康检查、配置读取、API 基础入口
- 可扩展登录鉴权、业务模块、数据库接入和文件服务
- 作为 Docker 编排里的核心 API 服务
- 当前已提供 `/health` 与 `/meta` 默认接口

### 文档与资产模块

- `assets/` 统一存放平台总图和 front / mobile / server 各自的视觉资产
- `docs/` 使用中文标准分类：`正式需求文档/`、`架构与设计/`、`部署与运维/`、`测试与验收/`、`方案与交接/`、`历史归档/`、`维护脚本/`
- `scripts/` 统一存放项目构建与运行脚本；`docs/维护脚本/` 只承接文档维护工具及说明
- `START-HERE.md` 和 `README.md` 作为首次接手入口

## 🛠️ 技术栈

| 层级 | 技术 | 说明 |
|---|---|---|
| 前端 | React + Vite + TypeScript | 管理后台基线 |
| 移动端 | React + Vite + TypeScript | H5 / 移动 Web 基线 |
| 后端 | Node.js + Fastify + TypeScript | API 服务基线 |
| 数据层 | PostgreSQL + Redis | 默认复用共享基础设施 |
| 基础设施 | Docker Compose | 默认编排三端应用，fallback 才启动独立数据库/缓存 |
| 开发工具 | pnpm workspace / tsx / TypeScript | 构建与开发工具链 |

关键依赖：

- `docker compose`：默认启动三端应用并连接共享 PostgreSQL / Redis。
- `README gate`：保证初始化出来的 README 不是极简空壳。

## 🏗️ 系统架构

### 架构设计

```text
┌────────────────────────────────────────────┐
│              Presentation Layer            │
│  omni-platform-front   omni-platform-mobile│
└────────────────────────────────────────────┘
                    ↓
┌────────────────────────────────────────────┐
│              Application Layer             │
│   REST API / Config / Health / Modules     │
└────────────────────────────────────────────┘
                    ↓
┌────────────────────────────────────────────┐
│                 Domain Layer               │
│   Platform Rules / Business Extensions     │
└────────────────────────────────────────────┘
                    ↓
┌────────────────────────────────────────────┐
│            Infrastructure Layer            │
│ PostgreSQL / Redis / Docker / File Assets  │
└────────────────────────────────────────────┘
```

### 架构说明

- 管理端、移动端和服务端彻底分目录，根目录只负责协调和编排。
- 平台级视觉资产不混放在文档目录，而是统一沉淀在 `assets/`。
- 文档层承载需求、设计、测试、部署与接口说明，便于交付和接手。
- Docker Compose 负责统一串联前端、移动端、后端、数据库和缓存。

## 📁 目录结构

```text
.
├── assets/
├── docs/
├── omni-platform-front/
├── omni-platform-mobile/
├── omni-platform-server/
├── scripts/
├── package.json
├── pnpm-workspace.yaml
├── docker-compose.yml
├── README.md
├── AGENTS.md
├── .agents/
│   ├── skills/                 # 8个 baseline + 动态 UI Skills
│   ├── vendor-skills.lock.json # 固定来源、许可证和本地 checksum
│   └── VENDOR-NOTICES.md
└── CLAUDE.md
```

### 目录说明

| 目录 / 文件 | 说明 |
|---|---|
| `assets/` | 根级统一视觉资产仓，按平台总图与各子项目分区管理 |
| `docs/` | 存放需求、设计、架构、测试、部署、接口和过程产物 |
| `omni-platform-front/` | 管理后台工程入口 |
| `omni-platform-mobile/` | 移动端工程入口 |
| `omni-platform-server/` | 服务端工程入口 |
| `package.json` | 根级统一命令入口，避免每次进入子项目执行 |
| `docker-compose.yml` | 根级统一部署编排入口 |
| `.agents/skills/` | 项目级 Skill 真值源和 schema v2 Profile manifest |
| `.agents/vendor-skills.lock.json` | 上游来源、固定 commit、许可证、本地 checksum 和安全适配 |
| `scripts/util-select-agent-profiles.sh` | 根据页面事实选择最小兼容 UI Profile |
| `scripts/util-verify-frontend-experience.sh` | 验证真实 UI 构建、浏览器、状态、无障碍与动效证据 |
| `START-HERE.md` | 首次接手导航 |

## 🚀 快速开始

### 环境要求

- `Node >= 20`
- `pnpm >= 10`
- `Docker >= 24`
- `Docker Compose`

### 安装依赖

```bash
cd <项目根目录>
pnpm install:all
```

### 配置环境变量

复制示例配置：

```bash
cp .env.example .env
```

关键配置项：

| 变量名 | 是否必填 | 说明 |
|---|---|---|
| `SERVER_PORT` | 是 | 服务端端口 |
| `FRONT_PORT` | 是 | 管理后台端口 |
| `MOBILE_PORT` | 是 | 移动端端口 |
| `POSTGRES_DB` | 是 | PostgreSQL 数据库名 |
| `POSTGRES_HOST` | 是 | PostgreSQL 主机，默认复用共享服务 |
| `REDIS_HOST` | 是 | Redis 主机，默认复用共享服务 |
| `API_BASE_URL` | 是 | 前端和移动端对接的 API 地址 |

### 启动项目

```bash
docker compose up -d --build
```

如果当前环境没有共享 PostgreSQL / Redis，再启用独立基础设施 profile：

```bash
cp .env.standalone.example .env
docker compose --profile standalone-infra up -d --build
```

如果只本地开发单独启动：

```bash
# 启动后端
cd omni-platform-server && pnpm dev

# 启动管理后台
cd omni-platform-front && pnpm dev

# 启动移动端
cd omni-platform-mobile && pnpm dev
```

### 默认访问地址

- Web：`http://127.0.0.1:7061`
- Mobile：`http://127.0.0.1:7062`
- API：`http://127.0.0.1:7060`

## 🔧 开发指南

### 常用命令

| 命令 | 说明 |
|---|---|
| `pnpm doctor` | 检查 Node、pnpm、Docker、Docker Compose |
| `pnpm graphify:doctor` | 检查 graphify 环境与报告状态，不触发构建 |
| `pnpm graphify:build` | 在明确需要时显式构建代码图谱 |
| `pnpm install:all` | 安装全部三端依赖 |
| `docker compose up -d --build` | 启动三端应用并连接共享 PostgreSQL / Redis |
| `pnpm docker:up:standalone` | 无共享基础设施时，启动独立 PostgreSQL / Redis fallback |
| `docker compose down` | 停止整个平台 |
| `pnpm dev:server` | 启动服务端开发模式 |
| `pnpm dev:front` | 启动管理后台开发模式 |
| `pnpm dev:mobile` | 启动移动端开发模式 |
| `pnpm build` | 构建全部子项目 |

### 关键配置入口

| 配置项 | 文件路径 | 说明 |
|---|---|---|
| 平台端口与地址 | `.env` | 根级统一端口与服务地址 |
| workspace 编排 | `pnpm-workspace.yaml` | 根级统一三端依赖安装入口 |
| Docker 编排 | `docker-compose.yml` | 整个平台部署入口 |
| 架构说明 | `docs/架构与设计/架构/spec-平台初始化架构说明.md` | 平台分层与边界说明 |
| 部署说明 | `docs/部署与运维/spec-docker部署说明.md` | Docker 运行方式和挂载说明 |

### 常见改动位置

- 改管理后台优先看 `omni-platform-front/`
- 改移动端优先看 `omni-platform-mobile/`
- 改接口优先看 `omni-platform-server/`
- 改部署优先看 `docker-compose.yml` 和 `docs/部署与运维/`
- 改项目规则优先看 `README.md`、`AGENTS.md`、`CLAUDE.md`
- 任务匹配时再读取 `.agents/skills/<name>/SKILL.md`，不要默认通读全部 Skill
- 修改项目 Skill 后运行 `pnpm verify:agents`；检查初始化必需集合时运行 `pnpm verify:agents:baseline`
- UI 开发前运行 scripts/util-select-agent-profiles.sh，显式提供 surface、stack、motion、phase、artifact。
- 初始化运行 pnpm verify:frontend-experience:contract；真实页面完成后填写 docs/测试与验收/frontend-experience.json 并运行 pnpm verify:frontend-experience。

### 二开建议

- 优先保留根级 `assets/`、`docs/`、Docker 编排和接手文件结构
- 新项目业务名称替换时，同步替换 `*-front / *-mobile / *-server`
- 若未来切到 Java / UniApp 等技术栈，保留目录命名和部署边界，不必强行保留当前实现语言
- 完整派生步骤可直接参考 `docs/方案与交接/方案文档/spec-平台母版派生说明.md`

### 环境边界

- 允许直接操作：`local`、`dev`
- 禁止直接操作：`test`、`uat`、`prod`
- 当前模板仅面向本地和开发环境初始化验证

## ✅ 开发与验证

### 代码检查

```bash
pnpm build --dir omni-platform-front
pnpm build --dir omni-platform-mobile
pnpm build --dir omni-platform-server
```

### 测试

```bash
当前模板未接入自动化测试，后续派生项目时补齐
```

### 构建

```bash
docker compose build
```

当前已验证：

- 根目录结构已按新平台规则创建
- `README.md / AGENTS.md / CLAUDE.md / .agents/skills / assets / docs` 已齐备
- `pnpm verify:agents:baseline` 与 `pnpm verify:agents:profiles` 输出 `STATE=agent_ready_done`
- `pnpm verify:frontend-experience:contract` 输出 `STATE=frontend_experience_contract_done`
- 三端目录已按 `*-front / *-mobile / *-server` 拆分
- Docker Compose 与三端 Dockerfile 已落盘
- 三端工程均已补成可构建最小母版

## 📦 部署说明

### Docker 部署

默认复用共享 PostgreSQL / Redis：

```bash
docker compose up -d --build
```

无共享基础设施时再启用 fallback：

```bash
cp .env.standalone.example .env
docker compose --profile standalone-infra up -d --build
```

### 部署建议

- 本地开发优先使用根目录 `docker-compose.yml` 连接共享基础设施
- 不要为每个项目默认创建独立 PostgreSQL / Redis 容器；只有共享服务不可用或明确要求隔离时，才启用 `standalone-infra`
- 后续真实项目上线时，可在此基础上再拆开发版与部署版 compose 文件
- 若需要日志、构建产物、配置挂载，可在 `docker-compose.yml` 增加 `volumes` 段，并在 `.env` 中收口对应路径与端口

## 📌 版本说明

- 当前版本：`1.0.0-alpha`
- 版本定位：平台型项目初始化模板验证版
- 下一步建议：把该模板继续沉淀为可复用的正式平台母版

## 📄 许可证

当前项目默认为内部初始化模板，不对外开源；如后续要开放共享，再补正式许可证。
