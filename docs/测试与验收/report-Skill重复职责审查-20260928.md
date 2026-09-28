# 内置 Skill 重复职责审查

## 范围与结论

检查母版 `.agents/skills/manifest.json`、16 份 `SKILL.md`、开发入口元数据、Profile 组合和 vendor lock。

- **16 个实体 Skill、8 个默认 baseline、8 个 Profile**。Profile 是组合规则，不是额外安装的 8 份 Skill。
- 没有同名 Skill，也没有正文 SHA256 完全相同的 Skill；这只能证明没有精确重复，职责是否重叠仍需人工判断。
- 不建议删除现有实体 Skill。重复出现的安全/验证底线不是独立职责冲突，按阶段选择即可，不应同时加载全部能力。
- 确认并修复一处真实混用：`backend-development/agents/openai.yaml` 原来同时写“implement or review”，现在开发只实施，审查交给 `backend-code-review`。
- 前后端开发不再要求老项目套用 React/TypeScript/Fastify；GSAP 的 React 生命周期规则改为条件适用，与非 React Profile 保持一致。

## 容易误判为重复的组合

| 组合 | 分工 | 处理 |
|---|---|---|
| karpathy-guidelines / project-verification | 前者约束目标与修改边界，后者要求真实验证证据 | 保留；范围快照归前者、收尾检查归后者，不新增“万能防漂移” |
| backend-development / backend-code-review | 实施 / 独立问题审查 | 保留；修正入口元数据的审查误触发 |
| frontend-development / frontend-code-review | 页面实施 / 正确性、无障碍与回归审查 | 保留，不让 review-only 请求进入实施 |
| frontend-code-review / impeccable-ui-polish | 代码与行为风险 / 已运行界面的视觉及交互精修 | 保留；polish 仅 review 阶段使用，不替代功能验收 |
| taste-visual-direction / ui-ux-pro-max-design-system | 视觉方向 / Token、组件状态与规范落地 | 保留；已有 DESIGN.md 高于二者，禁止两个独立视觉决策源 |
| ant-design-experience / data-product-ux | React 组件库落地 / 框架无关的数据任务、状态与流程 | 保留；非 React 不使用 Ant Design，数据体验可单独适用 |
| gsap-motion / gsap-motion-advanced | 基础生命周期与性能 / Timeline、ScrollTrigger 等高级组合 | 保留；高级能力先继承基础，Profile 不同时选择两个 motion 档位 |
| baoyu-design-prototyping / frontend-development | 隔离 HTML 评审原型 / 真实业务代码 | 保留；原型不进入业务目录，不用原型成功冒充业务交付 |
| ui-experience-orchestrator / 各 UI Skill | 选择兼容能力 / 执行具体工作 | 保留路由器，禁止其代替具体技能决策与验证 |
| handoff-project-safe / Spec Kit | 阶段交接 / 项目宪章与需求规格链 | 保留；前者不复制整段聊天，后者只有显式请求才集成 |

## Alembic 取舍

**不内置，不安装，不新增 database-migrations Skill。** 当前母版是 Node.js/Fastify 且没有真实业务 schema；在未知 ORM 与数据库运维方案前引入 Python/Alembic 没有必要。老项目已有迁移体系时还会形成第二套迁移真值。

用户真正需要的是多人可同步的版本化迁移工作流，已合入：

- `.agents/skills/backend-development/references/database-migrations.md`：唯一迁移体系、历史不可改写、多分支冲突、环境授权与恢复边界。
- `.agents/skills/project-verification/SKILL.md`：空库初始化、旧数据升级、重复执行和实际版本核对。
- `docs/架构与设计/配置/sql-change.sql`：明确为非执行的说明占位，不再称作 SQL 执行入口。

这些规则不实现数据库同步，不承诺项目克隆后已有业务表。实际业务项目仍需选定迁移工具、编写真实迁移并完成数据库验证。[Alembic 官方文档](https://alembic.sqlalchemy.org/en/latest/autogenerate.html)也要求审查自动生成候选，不能把它当成无风险的自动对表。

## 验证口径

运行项目本地 Skill verifier 与确定性 Profile 回归，核对 vendor SHA256；生产就绪复评单独按五维标准进行，不使用 Skill 路由评分代替生产评分。未执行上游自动更新、运行依赖安装、真实数据库访问或 Skill 删除。
