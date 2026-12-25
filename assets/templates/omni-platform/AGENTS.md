# Omni Platform — Agents 规则文件

## 项目信息

- **项目名**：Omni Platform
- **中文名**：通用平台项目初始化模板
- **项目根目录**：当前工作树根（以 `git rev-parse --show-toplevel` 为准）
- **项目定位**：用于验证新的平台型项目初始化规则是否满足多端拆分、文档分层、Docker 部署和视觉资产落盘要求。

## 子项目结构

```text
omni-platform-server/    后端服务基线（API / Auth / Health / Config）
omni-platform-front/     管理后台基线（PC Admin）
omni-platform-mobile/    移动端基线（H5 / 移动 Web）
```

每个子项目包含自己的 `AGENTS.md`。进入子目录工作时，根规则与最近的子项目规则共同生效；子项目文件只补充局部技术约束，不复制根级治理全文。

## 根目录约束

- `assets/`：存放架构图、设计图、流程图和视觉资产
- `docs/`：存放需求、设计、架构、测试、部署、接口与过程文档
- `README.md`：必须按共享模板生成并通过 gate
- 项目 README 默认不添加个人作者、GitHub 主页或联系邮箱；保留许可证要求的版权及第三方署名。
- `AGENTS.md`：面向 Codex 的项目接手口径
- `CLAUDE.md`：面向 Claude / 通用模型的项目接手口径
- `.agents/skills/`：面向 Codex 的项目级 Skill 单一真值源；按任务匹配后再读取完整 `SKILL.md`

## 文档与资产结构

```text
assets/
├── platform/
│   ├── architecture/
│   ├── design/
│   └── flow/
├── omni-platform-front/
│   ├── screenshots/
│   └── design/
├── omni-platform-mobile/
│   ├── screenshots/
│   └── design/
└── omni-platform-server/
    ├── architecture/
    └── api/

docs/
├── 正式需求文档/
├── 架构与设计/
│   ├── 架构/
│   ├── 接口/
│   ├── 配置/
│   └── 原型/
├── 部署与运维/
│   └── 发布记录/
├── 测试与验收/
│   └── 控制/
├── 方案与交接/
│   ├── 方案文档/
│   ├── 交接记录/
│   └── AI治理记录/
├── 历史归档/
└── 维护脚本/
```

## Docker 约定

- 根目录统一提供 `docker-compose.yml`
- 各子项目可各自带 `Dockerfile`
- 默认优先复用共享 PostgreSQL / Redis 基础设施，不为单个项目启动独立数据库或缓存容器
- 只有当前环境没有共享 PostgreSQL / Redis，或用户明确要求隔离时，才使用 `standalone-infra` profile 启动独立容器
- 共享基础设施默认端口：PostgreSQL `127.0.0.1:5432`，Redis `127.0.0.1:6379`
- 端口统一由根级 `.env` 管理

## 开发规则

1. 平台级配置优先收口到根目录 `.env`、`docker-compose.yml` 和 `docs/部署与运维/`
2. 业务与工程入口先在 README 和 START-HERE 中解释清楚，再扩代码
3. 架构图、流程图优先生成到 `assets/`，不要散落在 `docs/`
4. 任何新截图、临时文件、验证文件只能放当前项目的 `screenshots/` 和 `tmp/`
5. 新文档优先进入中文标准分类；不得重新创建 `product/engineering/delivery/testing` 平行目录

## AI 省 Token 接手规则

1. 首次进入项目先读 `AGENTS.md`、`START-HERE.md`、`README.md` 和 `docs/INDEX.md`
2. 不要默认通读整个 `docs/`；按任务类型读取对应子目录
3. 不要读取 `node_modules/`、`dist/`、`graphify-out/cache/`、`tmp/`、`screenshots/`
4. 前端任务优先读 `omni-platform-front/README.md` 和 `omni-platform-front/src/main.tsx`
5. 移动端任务优先读 `omni-platform-mobile/README.md` 和 `omni-platform-mobile/src/main.tsx`
6. 服务端任务优先读 `omni-platform-server/README.md` 和 `omni-platform-server/src/main.ts`
7. 架构问题先读 `graphify-out/GRAPH_REPORT.md`，不要读取 `graphify-out/cache/`

## Codex 项目 Skills

不要在每次任务中通读全部 Skill。先根据任务匹配 `description`，再加载对应目录：

| Skill | 使用场景 |
|---|---|
| `karpathy-guidelines` | 任何会修改代码或运行配置的任务 |
| `frontend-development` | 管理端或移动端 React/TypeScript 开发 |
| `frontend-code-review` | 前端 diff、文件或待提交改动审查 |
| `backend-development` | Fastify/TypeScript API 开发 |
| `backend-code-review` | 服务端正确性、安全、契约和数据完整性审查 |
| `project-verification` | 构建、测试、Docker、HTTP、浏览器验证 |
| `handoff-project-safe` | 阶段收口、会话切换和项目内交接 |
| `ui-experience-orchestrator` | 页面设计或实现前选择唯一主 UI Profile，并按需叠加动效与精修 |
| `frontend-interaction-components` | 生产 React 页面的日期、下拉/单选、toast、命令面板、OTP、数字滚动、轮播、拖拽排序、上传、表格、浮层等交互组件选型与验收 |
| `taste-visual-direction` | 品牌展示或移动 H5 的生产 UI 方向；先记录 Design Read、变更模式和三个视觉调节值，不接管原型或正式图片 |
| `baoyu-design-prototyping` | 高保真 HTML 原型、线框、交互探索和设计系统预览；不得作为生产代码或正式图片 |

- `.agents/skills/` 是 Skill 真值目录，不在 `AGENTS.md` 重复完整工作流。
- `.agents/skills/manifest.json` 的 `skill_routing` 是作用域真值：自动任务路由只使用项目清单声明的 Skill，不得回退到 `~/.agents/skills/` 或其他电脑上的全局 ECC Skill。
- 项目 Skill 缺失属于初始化完整性错误，必须报告并修复项目，不能用同名或近似的全局 Skill 静默补齐。
- 只有用户显式点名某个全局 Skill 时，才允许按 manifest 的 `allow_explicit_global` 使用，并必须在回复中标注其全局来源。
- 复杂项目治理默认走 Spec Kit：先阅读 `docs/方案与交接/AI治理记录/spec-kit-rules.md`。
- 更短触发词：`项目治理` 只做 constitution，`需求规划` 做 specify/plan/tasks，`规范实现` 做 implement/converge。
- “梳理项目原则 / 定项目方向 / 建立项目宪章”只执行 constitution，不修改业务代码；“按项目规范规划”停在 specify/plan/tasks；只有“按项目规范实现”才进入 implement/converge。
- 首次启用 Spec Kit 时先运行 `scripts/ensure-spec-kit.sh <project-path>` 审计划，再以 `--apply --expect-plan <PLAN_ID>` 应用；已有 `.specify/`、spec、plan、tasks、constitution 必须保留。
- `SKILL.md` 只保留触发条件和执行骨架，详细清单放在 Skill 自己的 `references/`。
- 修改任意项目 Skill 后运行 `pnpm verify:agents`；验证初始化必需集合时运行 `pnpm verify:agents:baseline`。
- UI 工作开始前必须确定 surface、stack、motion、phase、artifact，并运行 scripts/util-select-agent-profiles.sh；prototype/wireframe/design-system 只选 ui-prototype-html，implementation 才进入生产 UI Profile。
- implementation 自动叠加 `ui-interaction-components`：先复用既有设计系统或原生控件，再按真实缺口选择 sonner、cmdk、input-otp、number-flow、embla-carousel、dnd-kit、react-day-picker、react-dropzone、TanStack Table、Floating UI 中的合适库；不得一次装齐，不得把 cmdk 当表单下拉。初始化与 `--with-agent-skills` 升级只带规范，不安装依赖。
- Ant Design 只用于 React 管理端或数据产品；移动端和既有其他组件体系不得被强制替换。
- rich/advanced 动效才启用 GSAP；none/micro 优先 CSS。ui-polish 只在真实页面运行后启用。
- `ui-visual-premium` 或 `ui-mobile-premium` 加载 Taste 时，已有项目默认 `Redesign - Preserve`；不得静默改路由、导航、表单字段、埋点、品牌或法律文案，正式实现前先更新 `docs/架构与设计/DESIGN.md`。
- 实际 UI 交付必须填写 docs/测试与验收/frontend-experience.json 并通过 pnpm verify:frontend-experience；初始化只验证 --contract。

## Assets 规则

1. `assets/` 采用“根级统一资产仓 + 按平台与子项目分区”的方式，不在 `omni-platform-front / mobile / server` 内再重复创建独立 `assets/`
2. 平台总图、总流程图、统一设计规范统一放到：
   - `assets/platform/architecture/`
   - `assets/platform/design/`
   - `assets/platform/flow/`
3. 管理端专属截图、设计稿放到：
   - `assets/omni-platform-front/screenshots/`
   - `assets/omni-platform-front/design/`
4. 移动端专属截图、设计稿放到：
   - `assets/omni-platform-mobile/screenshots/`
   - `assets/omni-platform-mobile/design/`
5. 服务端专属架构图、接口说明图放到：
   - `assets/omni-platform-server/architecture/`
   - `assets/omni-platform-server/api/`
6. 根 README 引用资产时使用 `./assets/...`；子项目 README 引用资产时使用 `../assets/...`
7. 同一张图只保留一份正式版本，避免在多个子项目目录内复制同一图片
8. 资产分层说明以 `assets/README.md` 为准；后续新增图片目录时，先补该说明文件，再补图片与 README 引用
9. README 中用于展示的图片必须直接写成 `![说明](路径)`，不得放入 ```md 代码块；只有“引用示例”才允许使用代码块

## 设计图生成规则

1. 图片先走 `platform-project-skill/references/image-orchestration.md`：项目头图用 Cover 策划，架构/流程/拓扑用 Infographic 策划，多页卡片和漫画只作为已确认 optional 场景；最终统一由 Codex 原生 `imagegen` 渲染
2. 正式生图前必须对同一项目概览生成5张 `16:9`、`normal` / `1K` 候选与提示词，展示后等待用户选择；除非当前用户明确授权跳过，不得直接生成正式图
3. 预览仅放 `assets/style-previews/`，不得登记、写入正式 README 或进入 visual acceptance；深蓝/青色霓虹最多1张，且无品牌依据时不得作为默认
4. 用户选择后一次性确认 palette、rendering、mood、typography、text level、references、required/optional 范围和布局变化权限，写入 `assets/style-direction.md`；正式内容固定使用简体中文
5. `style_preview_done` 和 `style_direction_done` 前不得登记正式图片；所有正式提示词继承 `style-direction.md`
6. 根 README 只生成5类 `zh-CN` 项目认知图，共5张；不得生成 `docs/README_en.md`、英文图片或英文图片提示词
7. 5类认知图统一放到 `assets/platform/cognition/zh-CN/`：项目头图、业务协同流程、系统架构、工单状态流转、部署与集成拓扑
8. 管理端、移动端、服务端的 UI 图和模块图属于按需项，不得为了凑齐初始化数量生成空洞占位图
9. 按需图生成后必须登记到 `asset-manifest.json.extra`，并由对应子项目 README 直接引用
10. 所有最终图片必须通过 Codex 原生 `imagegen` 生成，不得用 Mermaid、SVG、HTML 截图或本地脚本伪装
11. 新增图片后，必须同步更新 `assets/README.md` 和实际使用该图的 README 引用路径
12. required 和所有已生成 optional 图片必须按 `docs/测试与验收/checklist-图片人工验收.md` 留证，`visual_acceptance_done` 前不得报告初始化完成

## 任务范围与数据变更

多文件实现前按 `karpathy-guidelines` 建任务范围快照，收尾运行 `scripts/util-verify-task-scope.py check`。越界不得自行扩大白名单。

数据库变更沿用现有唯一迁移体系；先读后端 Skill 的 `references/database-migrations.md`。本项目骨架不安装 Alembic、不自动连接或同步数据库。

### 页面技能按场景自动选择

不要求用户点名技能；根据实际交付物给 `scripts/util-select-agent-profiles.sh` 补充至多一个 `--scenario`，读取对应项目级 SKILL.md：

| 场景 | 参数 | 技能 |
|---|---|---|
| 品牌首页、营销落地页需要视觉方向 | brand-landing | hallmark |
| 现有管理台、表单或卡片的可读性与交互打磨 | interface-polish | jakub-interface |
| 交付逐页播放的 HTML 演示或路演稿 | presentation | frontend-slides |
| 按有权复用的参考站或截图还原页面 | reference-rebuild | clone-website |

优先按交付物区分：演示不是普通网页；明确要求还原时不另作风格重构。其他实现任务不传此参数；普通原型、线框图与设计系统预览沿用 Baoyu 原型流程，不叠加场景技能。纯后端工作不走 UI 路由。
