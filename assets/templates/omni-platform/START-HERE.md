# START HERE

## AI 最小接手顺序

1. `AGENTS.md`
2. `README.md`
3. `docs/INDEX.md`
4. UI 任务先用 `scripts/util-select-agent-profiles.sh` 确定 surface/stack/motion/phase，再读取选中的 Skill；其他任务按 description 匹配
5. `docs/documents/spec-平台母版派生说明.md`
6. 按任务进入 `omni-platform-front/`、`omni-platform-mobile/` 或 `omni-platform-server/`

## 什么时候读完整 docs

- 写需求：读 `docs/requirements/`
- 做 UI：读 `docs/design/DESIGN.md` 和 `docs/design/UI交互设计规范.md`
- 做后端：读 `docs/design/技术方案.md`、`docs/api/`、`omni-platform-server/README.md`
- 做部署：读 `docs/deployment/` 和 `docker-compose.yml`
- 做验收：读 `docs/testing/`、`docs/control/`、`docs/release/`

## 这个项目验证什么

- 平台型项目是否按 `*-platform` 命名
- 根目录是否同时具备 `README.md / AGENTS.md / CLAUDE.md / assets / docs`
- `pnpm verify:agents:baseline` 与 `pnpm verify:agents:profiles` 是否输出 `STATE=agent_ready_done`
- `pnpm verify:frontend-experience:contract` 是否输出 `STATE=frontend_experience_contract_done`
- 是否采用 `*-front / *-mobile / *-server` 三端拆分
- 是否提供 Docker 部署基线
- 是否把架构图、设计图、流程图沉淀到 `assets/`
- required 与已生成 optional 图片是否通过 `STATE=visual_acceptance_done`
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
