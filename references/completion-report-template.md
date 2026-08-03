# Completion Report Template

模型在向用户报告"初始化完成"前，**必须** 用以下结构输出（不允许省略任何段，不允许编造数据）。

## 模板

```markdown
## 初始化完成报告 — <project-slug>

### 1. Scaffold (STATE=scaffold_done)
- 派生路径：<absolute-path>
- 命名替换：slug=<slug> / display=<display-name> / chinese=<中文名>
- 三端目录：<base>-front, <base>-mobile, <base>-server
- 局部规则：front/mobile/server `AGENTS.md` 3/3

### 2. Codex 就绪 (STATE=agent_ready_done)
- baseline Skills：karpathy-guidelines / frontend-development / frontend-code-review / backend-development / backend-code-review / project-verification / handoff-project-safe / ui-experience-orchestrator
- Skill 真值目录：`.agents/skills/`
- agents/openai.yaml：全部 baseline 与 Profile Skill 有效
- util-verify-agent-skills.sh --baseline → STATE=agent_ready_done
- util-verify-agent-skills.sh --profiles → STATE=agent_ready_done
- util-verify-frontend-experience.sh --contract → STATE=frontend_experience_contract_done
- UI Profile 路由：<验证过的 facts → profiles>
- codebase-memory-mcp：<not enabled by default / project-local enabled with approval / blocked>

### 3. 资产生成 (STATE=asset_done)
| image_type | path | sha256 (前12位) | generated_at | generated_by |
|---|---|---|---|---|
| project-hero | … | … | … | image_gen |
| business-collaboration-flow | … | … | … | image_gen |
| system-architecture | … | … | … | image_gen |
| ticket-status-flow | … | … | … | image_gen |
| deployment-integration-topology | … | … | … | image_gen |
- 已校验：全部 ≠ 母版 hash ✅
- 根 README 5类中文图 + 英文 README 5类英文图 ↔ manifest 双向一致 ✅
- 子项目按需图：<未生成 / 列出已登记 extra> ✅

### 4. 图片人工验收 (STATE=visual_acceptance_done)
- 验收清单：`docs/testing/checklist-图片人工验收.md`
- 验收记录：`assets/visual-acceptance.json`
- 已验收：required 10/10；extra <n>/<n>
- reviewer：<姓名或角色>
- verify-visual-acceptance.py → STATE=visual_acceptance_done

### 5. README 引用更新
- 根 README：<n> 处图片引用
- 子项目 README：<n>(front) / <n>(mobile) / <n>(server)
- 英文 README：5类英文认知图，`en-project` gate pass=true

### 6. 校验 (STATE=validation_done)
- util-verify-agent-skills baseline/profiles → STATE=agent_ready_done
- util-verify-frontend-experience --contract → STATE=frontend_experience_contract_done
- verify-assets.sh        → STATE=asset_done
- verify-visual-acceptance.py → STATE=visual_acceptance_done
- check-project-baseline  → STATE=baseline_done
- readme-gate.py          → pass=true
- docker compose config   → default/standalone exit 0
- validate-platform-project.sh → STATE=validation_done

### 7. 未完成项 / 已知风险
- 无 / <逐条列出>

### 8. 最终状态
- STATE=initialization_done ✅
```

## 触发规则

- 任意一个 `STATE=*_failed` 出现 → 回复改为"阶段性进展报告"，不能用"完成"措辞
- `visual_acceptance_done` 缺失时，即使图片文件和 hash 合法也不能报告完成
- 表格里任意一行的 `generated_by` 不是 `image_gen` → 必须在第 5 段显式说明原因
- 任意"未完成项"非空 → 必须在第 6 段把状态改为 `STATE=partial_done` 而不是 `initialization_done`

## 反模式（禁止）

- ❌ 不出表格，只写"已生成10张图"
- ❌ 表格里 sha256 列填"已生成"等文字
- ❌ 校验段写"已通过"但不附 STATE 行
- ❌ 用"基本完成 / 大致完成"等模糊措辞替代 STATE
