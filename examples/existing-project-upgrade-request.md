# 老项目升级调用示例

## 推荐：保守升级

```text
使用 $platform-project-skill 按 existing 路由升级这个老项目：<项目绝对路径>。

先运行 inspect-project 和 upgrade-existing-project.sh --dry-run，只读分析后告诉我项目类型、缺口、计划修改文件和风险；确认属于安全补齐后再执行。

目标：补齐 AGENTS.md、CLAUDE.md、START-HERE.md、AI 接手说明和升级报告。保留现有业务代码、目录结构、技术栈、构建方式、部署方式和已有 README 内容。不要重命名、搬目录、全仓格式化、删除文件、安装全局 MCP、自动索引或添加 graphify Hook。

完成后运行 existing baseline 和适用的 README gate，报告新增、修改、明确未改动的内容以及未验证项。不要提交、推送或发布。
```

## 完整认知升级

```text
使用 $platform-project-skill 按 existing 路由升级这个老项目：<项目绝对路径>。

先 inspect + dry-run，保持非侵入原则。在基础 AI 接手层之外，评估并补齐中文项目 README、5类简体中文项目认知图、图片 manifest 和人工视觉验收记录。只有确有真实页面或稳定模块边界时，才生成 front/mobile/server 的中文 UI 图和模块图。不新建英文 README、英文图片或英文提示词。

代码量足够且图谱有价值时，先运行 graphify doctor，再显式构建代码图谱；不要安装自动 Hook。图片先生成5张低清候选并等待选择，形成 `style-direction.md` 后再用 Codex 原生 `imagegen` 生成正式图，逐图连同提示词登记并通过 visual_acceptance_done。完成后运行适用于老项目的 baseline、README、资产和安全检查。

未经确认不要改业务代码、技术栈、目录、数据库命名或部署策略，不要提交、推送或发布。
```

## 预期执行路由

1. `scripts/inspect-project.sh <path>`
2. `scripts/upgrade-existing-project.sh <path> --dry-run`
3. 按非侵入边界执行确认后的升级
4. 输出 `docs/方案与交接/AI治理记录/report-老项目AI能力升级.md`；已有旧路径时保留兼容，不自动迁移
5. `scripts/check-project-baseline.sh --existing <path>`

如果目标是复制公开仓库后重命名、产品化或公开发布，应改走 `open-source-fork`，不要使用普通 `existing` 路由。

## 0.9.0 执行边界

升级、Spec Kit 与母版同步默认只计划。审核后使用相同选项加 `--apply --expect-plan <PLAN_ID>`；完整项目 Skills 迁移另加 `--with-agent-skills`。操作与恢复契约见 `references/upgrade-safety.md`。
