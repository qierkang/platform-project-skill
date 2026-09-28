# Known Risks & Watchlist

## Open Risks (按 0.2.0 持续观察)

### R-001 母版 drift
- 母版 (`assets/templates/omni-platform/`) 与外部真实 omni-platform 项目易脱节
- **应对**：每次外部母版变更后必须跑 `scripts/sync-omni-template.sh <source>`，并在 `governance/CHANGELOG.md` 记录
- **检测**：派生新项目时若用户反馈"模板里没有 X"，立即评估是否需要同步

### R-003 老项目的 `assets/` 用作框架约定路径
- Go embed / Java resources / Python 包，根 `assets/` 可能有特殊语义
- **应对**：`upgrade-existing-project.sh` 默认不写 `assets/platform/*`，必须显式 `--with-assets`
- **检测**：升级前看 `.gitignore`、`go.mod`、`pom.xml`，有疑问问用户

### R-004 触发词冲突
- skill description 和"新项目初始化标准"、"项目初始化"、"创建项目"等用户全局规则可能撞车
- **应对**：跑 skill 前显式确认"用 platform-project-skill 还是通用初始化脚本？"

### R-005 PNG 资产体积偏大（4×1.5MB）
- skill 自带的 4 张架构图每次加载都是潜在 token / 网络成本
- **应对**：模型不要主动 Read PNG，只在派生产物里引用路径

### R-006 名称替换误伤
- `omni-platform` 是子串：若用户业务字符串恰好含该 substring，会被一并替换
- **应对**：派生后必跑 `check-project-baseline.sh` 的残留扫描；目前长串 `omni-platform-{front,mobile,server}` 已优先匹配

### R-007 公开仓库派生被误判为普通老项目升级
- 下载/克隆公开仓库到新项目名后，如果只走 `existing`，模型容易保留原 README 并追加短说明，漏掉完整中文 README、顶部 social preview 和中文图片。
- **应对**：触发 `open-source-fork` 路由，并运行 `check-project-baseline.sh --existing --open-source <path>`。
- **检测**：`check-open-source-readme.sh` 检测 `Original README follows`、缺失 social preview 和缺失 `zh-CN` 图片引用。

### R-008 项目 Skill 与真实代码栈漂移
- `.agents/skills` 可能在框架、目录或命令变化后继续描述旧行为。
- **应对**：初始化生成 manifest schema v3，声明8个 baseline Skill、生成器来源与 project-local-only 路由；其他 UI 能力必须由 Profile 声明并通过 vendor lock 追溯。
- **检测**：修改 Skill 后运行 `pnpm verify:agents`，初始化回归运行 `pnpm verify:agents:baseline`；技术栈或包脚本变化时同步审查触发描述、路径与验证命令。

### R-009 Agent 适配链接失效
- 后续若为 Claude/Codex 旧目录增加逐项符号链接，源 Skill 删除或重命名可能留下 dangling link。
- **应对**：`.agents/skills` 保持单一真值源，适配层只使用逐 Skill 符号链接，不复制正文。
- **检测**：`scripts/util-verify-agent-skills.sh` 检测可选 `.claude/skills` 与 `.codex/skills` 中的失效链接。

### R-011 CI 图片只验证资产机制，不验证视觉质量
- 派生 CI 使用显式标记的 `ci-fixture` 字节文件测试 manifest、hash、引用和状态机，不代表真实项目图片交付。
- **应对**：生产校验只接受 `generated_by=image_gen`；测试 fixture 必须显式设置 `PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1` 且 reviewer 固定为 `ci-fixture`。
- **检测**：真实初始化必须逐图调用 `image_gen`，并以非 fixture reviewer 完成 hash 绑定的7项人工验收。

## Open Risks (0.5.0)

### R-012 外部 Skill 上游漂移
- 固定 commit 会逐渐落后于上游，新规则和安全修复不会自动进入项目。
- 应对：只在明确维护任务中比较上游 diff，更新 vendor lock 后跑全部 Profile、负向门禁和完整派生回归。
- 禁止：初始化时联网自动更新或运行上游安装器。

### R-013 Profile 路由事实填写错误
- surface、stack、motion、phase、artifact 如果判断错误，选择器仍可能给出形式正确但不适用的组合。
- 应对：UI Orchestrator 必须先读技术栈、设计基线和真实页面目标；无法确认时采用最小能力并公开假设。
- 检测：回归覆盖 React 数据端、框架中立数据端、隔离 HTML 原型、设计系统预览和非法枚举；原型路由不得出现 frontend-development、GSAP 或 ui-polish。

### R-014 前端体验证据依赖真实人工与浏览器行为
- JSON schema 可以验证字段、状态和证据路径，不能单独证明截图内容真实或用户任务一定顺畅。
- 应对：保留 reviewer、时间、真实 build 和浏览器证据；高风险页面继续做人工任务验收和视觉检查。
- 禁止：用初始化模板、空页面或 CI fixture 对真实项目宣称 frontend_experience_done。

### R-015 生成模型可能不完全遵守风格方向
- 预览差异与 `style-direction.md` 只能约束提示词和选择过程，不能保证模型每次严格复现材质、字体或文字。
- 应对：正式提示词必须继承视觉方向；简体中文文字错误只能改提示词重生成，不能覆盖位图修补。
- 检测：人工验收核对风格一致性、文字、关系和 locale；图片变化使 hash 验收失效。

### R-016 显式跳过预览证据依赖诚实记录
- 机器可验证授权原文字段存在，但无法独立证明它一定来自当前用户消息。
- 应对：只允许当前请求的明确口令；记录原文、confirmed_by=user 与时间，不接受旧偏好或代理推断。
- 检测：交付审查对照当前任务上下文；缺授权原文时 `style_preview_failed`。

### R-017 Taste v2 实验规则漂移或越权
- 上游 v2 仍在迭代，且包含默认框架、依赖、字体、图标、英文标点、图片优先和强视觉风格意见，直接同步可能覆盖项目事实与技术栈。
- 应对：只回迁经过审查的 brief、改版模式、反模板化和 pre-flight 概念；固定 commit，不运行安装器或自动更新。
- 检测：派生回归检查 reference、来源 commit、Profile 隔离和 vendor checksum；升级上游前重新审查与 Baoyu、GSAP、Impeccable、UI UX Pro Max 的职责重叠。

### R-018 全局 Skill 回退导致跨电脑行为漂移
- 不同电脑可能安装不同版本或不同集合的 `~/.agents/skills`，导致同一仓库自动选择不同工作流。
- 应对：新项目 manifest schema v3 固定 `project-local-only`，禁止自动全局回退，只允许用户显式点名全局 Skill。
- 检测：项目验证器检查路由字段；派生回归在空临时 `HOME` 下运行 baseline，并对 `allow_global_fallback=true` 做负向测试。

## Closed Risks (0.2.x 已修)

| ID | 描述 | 修复版本 |
|---|---|---|
| C-101 | scaffold 完成被误报为初始化完成（adaishu-site-platform 实战暴露） | 0.3.0 (状态机 + verify-assets + 报告模板) |
| C-102 | 无 asset-manifest，无法机读判断 image_gen 是否真跑过 | 0.3.0 |
| C-103 | 无模板图 hash 黑名单，"拿占位图蒙混"无法识别 | 0.3.0 |
| C-104 | README ↔ 资产无双向校验，孤儿图和未登记引用都不报错 | 0.3.0 |
| C-105 | check-baseline 输出无机读 STATE 行，模型容易"自由发挥" | 0.3.0 |
| C-106 | workflow 无 Stop Conditions，image_gen 可被静默跳过 | 0.3.0 |
| C-107 | 公开仓库派生只按老项目升级交付，README 母版和双语资产缺失 | 0.4.0 (`open-source-fork` + `check-open-source-readme.sh`) |
| C-108 | 全局 MCP 自动安装/注册/索引可造成跨项目资源失控 | 0.4.0（项目内显式包装器 + 无自动索引） |
| C-109 | Edit/Write 后自动全量 graphify 且吞错，造成性能与可观测性风险 | 0.4.0（移除 Hook，改为按需显式运行） |
| C-110 | `validation_done` 被结构子检查提前输出，无法代表完整验证 | 0.4.0（总验证器独占状态） |
| C-111 | 英文母版过短且未进入专用 README gate | 0.4.0（完整英文母版 + `en-project` profile） |
| C-112 | 图片 hash 合法但内容错误仍可通过机器门禁 | 0.4.0（逐图人工验收、reviewer、时间与 hash 绑定） |

## Closed Risks (0.1.x 已修)

| ID | 描述 | 修复版本 |
|---|---|---|
| C-001 | 母版含 `/Users/qierkang/...` 绝对路径 | 0.2.0 |
| C-002 | `pnpm-lock.yaml` 被 perl 替换破坏 | 0.2.0 (rsync + perl 跳过) |
| C-003 | `POSTGRES_DB=omni_platform` 下划线版从不替换 | 0.2.0 |
| C-004 | graphify hook 写死绝对路径 | 0.2.0 |
| C-005 | 子项目 README 含绝对 cd 路径 | 0.2.0 |
| C-006 | `star-billiards-platform` / `报销台账` 业务残留 | 0.2.0 |
| C-007 | `upgrade-existing-project.sh` 盲建 `assets/platform/*` | 0.2.0 (默认 SKIP) |
| C-008 | `upgrade-existing-project.sh` 与 `.claude/CLAUDE.md` 重复 | 0.2.0 |
| C-009 | `upgrade-existing-project.sh` 不感知 `.gitignore` | 0.2.0 |
| C-010 | `upgrade-existing-project.sh` 对所有语言用 Node 模板 | 0.2.0 |
| C-011 | `check-project-baseline.sh` SIGPIPE 风险 | 0.2.0 (循环+break) |
| C-012 | `sync-omni-template.sh` 无来源校验，`--delete` 可能误删 | 0.2.0 |
| C-013 | SKILL.md 罗列 9 个 references + 嵌入规则，渐进加载形同虚设 | 0.2.0 (削到 32 行 + INDEX) |
| C-014 | 缺 hybrid 路径 references | 0.2.0 (workflow-hybrid.md) |

## 0.9.0 剩余边界（2026-09-28）

- 文件事务是可恢复、逐文件原子替换，不是跨文件/数据库原子提交。保留空目录、锁与回执；硬终止后需要按回执恢复。
- 未知版本的本地 Skill 定制需要人工合并；不通过强制覆盖来提高升级通过率。
- Scope 门禁不理解业务语义，也不覆盖被忽略文件、外部数据库、远端变更或子模块。
- 支持范围与证据是本地 macOS 和配置的 CI 流程；没有真实客户生产升级或 Windows 原生验收，不能据此承诺所有项目安全。
- 继续区分 CI 图片/体验夹具、真实构建、人工视觉验收和正式发布；未执行的环节必须报告。
