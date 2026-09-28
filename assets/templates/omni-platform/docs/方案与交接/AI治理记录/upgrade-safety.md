# 升级安全契约（0.9.0）

## 运行条件与默认边界

- 支持 macOS / Linux、Bash、Python 3.10+、Git；安装完整 Skills 的验证还需要 Node.js。Windows 原生文件锁语义未验证，不声称支持。
- 默认只计划，不写目标托管文件；真正应用必须显式 `--apply`。推荐同时传 `--expect-plan`，母版同步强制要求该参数。
- 项目有 `.gitignore` 却没有自己的 `.git` 时阻断，不能借上层仓库忽略规则猜测；由用户决定是否初始化该项目 Git。
- 业务源码、框架、构建系统、数据库及部署不在普通 AI 接手升级的写入范围。
- `--with-agent-skills` 仅安装项目本地指南与相关验证工具，不安装这些指南提及的运行时依赖。

## 审计划、再应用

```bash
bash scripts/upgrade-existing-project.sh /path/to/project --with-agent-skills --with-platform-docs
# 检查所有 ADD / UPDATE / KEEP / SKIP，记录输出的 PLAN_ID。
bash scripts/upgrade-existing-project.sh /path/to/project --with-agent-skills --with-platform-docs --apply --expect-plan <PLAN_ID>
```

所有选项必须在计划与应用两次保持一致。计划 ID 绑定目标路径、Skill 版本、逐文件内容散列、模式和动作；审批后文件变化会使旧计划失效。`--json` 只在不带 `--apply` 时保证 stdout 是单一 JSON。

`--with-assets`、`--with-platform-docs`、`--with-spec-kit` 继续按需显式启用。已有报告默认保留；需要本轮人读报告时两次都加 `--refresh-report`。最新执行事实以回执为准，不能把保留的旧报告当作本次验收。

## 文件边界与冲突

- 每个托管路径逐段以 no-follow 方式检查。文件/目录软链接、文件占据目录位置、路径越界在写入前失败；不通过普通字符串前缀判断安全。
- 按路径核对 Git ignore，包括嵌套规则与已跟踪但被 ignore 规则匹配的路径；普通项跳过并报告 `upgrade_partial`。
- 必需 Skill 组件、所有权指纹或审计位置被忽略时阻断；不能跳过后仍宣称完整就绪。
- 不改已有业务 README；AGENTS/CLAUDE 的新增治理块必须作为 UPDATE 出现在计划与报告中，且保留原内容和权限。
- `.agents/platform-managed.json` 保存已安装文件指纹。未修改的已知 0.8.0 内容或匹配所有权指纹的文件可更新；未知定制一律保留并要求人工合并。更早版本无可信基线时不强制覆盖。
- 迁移 manifest 时保留自定义字段、额外 Skill、非冲突 Profile；完整 bundle 验证通过后才可报告升级完成。只补文档不改 generator.version。

## 可恢复执行，不冒充全局原子事务

- 使用项目锁避免两个本工具实例并行升级；逐文件采用原子替换，写前核对原始散列，写后核对整个计划。
- 把更新/删除前的文件以权限 `0600` 保存到 `docs/方案与交接/AI治理记录/升级事务/<id>/before-*.bin`；已有旧报告目录则沿用其同级审计位置。
- `receipt.json` 记录计划、意图、备份、状态；`state=verified` 表示本次逐文件验证通过，不代表业务或生产发布验收通过。
- 可捕获异常自动恢复文件；硬终止/断电后用同一入口 `--rollback <相对回执路径>` 恢复。不会覆盖执行后的人工修改，遇到冲突报告 `rollback_conflict`。
- 空目录、项目锁与审计证据保留。备份可能包含原文件的私有内容，**不要直接提交 before-*.bin**；本机制不是整库/全仓备份。
- 不承诺跨文件同时可见、硬件故障下的全局原子性、恶意进程并发重挂载防护，或数据库回滚。恢复操作仍须审阅回执，不是应用升级的业务回滚。

## Spec Kit

`ensure-spec-kit.sh` 也默认计划，审核后用 `--apply --expect-plan`。要求用户事先安装可信 `specify` CLI；不自动联网安装。

CLI 只在调用方所属项目的 `tmp/spec-kit-*` 隔离目录执行，以参数数组传路径，随后计划/应用输出；**预演可能创建并清理暂存文件，不声称全文件系统零写入**。不会在业务项目里直接运行 `specify init --force`。

已有 constitution/spec/plan/tasks 禁止改写；只允许无损扩充已知集成元数据。CLI 非零、状态 warning/error、输出越界、覆盖或缺失都会失败。只有实际应用及逐文件验证通过才输出 `SPEC_KIT_READY=1`；dry-run 永远不输出就绪。

## 母版同步

先验证源结构、中文目录、Skills 和来源指纹，再构建包含删除项的完整计划。应用必须使用已审计划 ID，保留变更前文件及 `governance/sync-transactions/` 回执；异常恢复，不再先 `rsync --delete` 后检查。

同步不自动查最新上游；不要对未审来源运行模板内容。源与目标不得相同或相互嵌套，依赖、缓存、真实环境文件不参与同步。
