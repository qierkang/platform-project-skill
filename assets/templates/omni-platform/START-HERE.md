# START HERE

## AI 最小接手顺序

1. `AGENTS.md`
2. `README.md`
3. `docs/INDEX.md`
4. UI 任务先用 `scripts/util-select-agent-profiles.sh` 确定 surface/stack/motion/phase/artifact；HTML 原型自动走 Baoyu Design，真实实现回到生产 Profile
5. `docs/product/documents/spec-平台母版派生说明.md`
6. 按任务进入 `omni-platform-front/`、`omni-platform-mobile/` 或 `omni-platform-server/`

## 什么时候读完整 docs

- 写需求：读 `docs/product/requirements/`
- 做 UI：读 `docs/product/design/DESIGN.md` 和 `docs/product/design/UI交互设计规范.md`
- 做后端：读 `docs/product/design/技术方案.md`、`docs/engineering/api/`、`omni-platform-server/README.md`
- 做部署：读 `docs/delivery/deployment/` 和 `docker-compose.yml`
- 做验收：读 `docs/testing/`、`docs/testing/control/`、`docs/delivery/release/`

## 这个项目验证什么

- 平台型项目是否按 `*-platform` 命名
- 根目录是否同时具备 `README.md / AGENTS.md / CLAUDE.md / assets / docs`
- `pnpm verify:agents:baseline` 与 `pnpm verify:agents:profiles` 是否输出 `STATE=agent_ready_done`
- Agent 校验是否同时输出 `SKILL_SCOPE=project-local-only` 与 `GLOBAL_FALLBACK=disabled`，保证换电脑后不依赖全局 ECC Skill
- `pnpm verify:frontend-experience:contract` 是否输出 `STATE=frontend_experience_contract_done`
- 是否采用 `*-front / *-mobile / *-server` 三端拆分
- 是否提供 Docker 部署基线
- 是否把架构图、设计图、流程图沉淀到 `assets/`
- 正式图片前是否完成5张低清风格候选或留存当前用户的显式跳过授权，并达到 `STATE=style_preview_done`
- 是否把用户一次性确认的视觉方向写入 `assets/style-direction.md` 并达到 `STATE=style_direction_done`
- required 与已生成 optional 图片是否通过 `STATE=visual_acceptance_done`
- 是否只生成5张 `zh-CN` required，并且没有 `docs/README_en.md`、英文提示词或 `assets/**/en/` 目录
- 是否让 AI 先读短入口，再按任务读取对应文档，避免一次性吞完整 docs

## 推荐命令

- UI Profile 列表：`pnpm profiles:list`
- 前端体验契约：`pnpm verify:frontend-experience:contract`
- 环境检查：`pnpm doctor`
- 安装全部依赖：`pnpm install:all`
- 构建全部子项目：`pnpm build`
- 图谱环境检查：`pnpm graphify:doctor`
- 显式构建代码图谱：`pnpm graphify:build`
- Docker 启动：`pnpm docker:up`
- 无共享数据库/Redis 时：`cp .env.standalone.example .env && docker compose --profile standalone-infra up -d --build`
