# State Model

平台项目初始化包含八个阶段状态，并使用 baseline_done 作为结构子检查信号；阶段禁止跨越。只有 initialization_done 才允许对用户说“初始化完成”。

    scaffold_done
      -> agent_ready_done
      -> style_preview_done
      -> style_direction_done
      -> asset_done
      -> visual_acceptance_done
      -> validation_done
      -> initialization_done

其中：

    initialization_done =
      scaffold_done
      and agent_ready_done
      and style_preview_done
      and style_direction_done
      and asset_done
      and visual_acceptance_done
      and validation_done

## scaffold_done

- 三端目录、根入口文件、局部 AGENTS、Docker、docs 与 assets 已派生并完成命名替换。
- 资产 manifest 和5张简体中文必需图片待办已生成；默认不包含英文 README 或英文图片待办。
- 项目包含8个 baseline Skill、可选 UI Profile Skill、vendor lock、Profile 选择器和前端体验验收契约。
- 该状态只代表脚手架落盘，不代表 Skill、图片、构建或体验通过。

## agent_ready_done

- .agents/skills/manifest.json 为 schema v2。
- baseline 明确声明8个必需 Skill。
- 每个发现的 Skill 都被 baseline 或 Profile 声明。
- 所有 Skill 的 name、description、agents/openai.yaml 和相对路径有效。
- UI Profile 的类型、Skill 引用、冲突关系和 surface/stack/motion/phase/artifact 确定性选择字段有效。
- `artifact=implementation` 会自动叠加 `ui-interaction-components`（生产交互组件规范，不安装依赖）；`artifact=prototype` 不得选择它。
- `artifact=prototype` 只选择 ui-prototype-html 与 baoyu-design-prototyping；不得加载生产 frontend-development、GSAP 或 ui-polish。
- vendor lock 固定来源提交和许可证，并明确关闭自动安装、自动更新、全局 MCP 和 provider hooks。
- scripts/util-verify-agent-skills.sh --baseline 与 --profiles 均输出 STATE=agent_ready_done。
- scripts/util-verify-frontend-experience.sh --contract 输出 STATE=frontend_experience_contract_done。

agent_ready_done 只证明开发能力和验收契约已就绪，不证明具体页面体验合格。

## style_preview_done

- 默认路径：同一项目概览信息已生成5张 `16:9`、`normal` / `1K` 低清候选及5份提示词。
- 5张候选使用相同项目信息和信息密度，具有5个不同风格族、至少4种 rendering 和至少4种构图；深蓝/青色霓虹最多1张。
- 预览全部位于 `assets/style-previews/`，未进入正式 manifest、README 或 visual acceptance。
- 显式跳过路径：当前用户明确授权跳过预览，授权原文已记录在 `style-direction.md`。
- scripts/verify-style-previews.py 输出 STATE=style_preview_done。

## style_direction_done

- 用户已选择候选编号，或明确授权按指定风格直接生成。
- `assets/style-direction.md` 完整记录 project facts、palette、rendering、composition、typography、mood、text level、locale、reference、required/optional 范围、scene routing、禁用风格和最终规则。
- 所有前置选择一次性确认，`confirmed_by: user` 且含确认时间。
- scripts/verify-style-direction.py 输出 STATE=style_direction_done。

## asset_done

- scripts/verify-style-direction.py 已输出 STATE=style_direction_done；缺少已确认视觉方向时不得登记或批量生成正式资产。
- asset-manifest required 全部登记真实生成时间和 sha256。
- required 文件存在、hash 匹配且不复用模板图。
- README 的本地图都在 manifest 中。
- 5张简体中文必需图均被根 README 引用，manifest 不包含英文 required 图片。

## visual_acceptance_done

- 5张 required 与所有已生成 optional 图片具有当前 hash 对应的人工 PASS 记录。
- 每条记录包含 reviewer、reviewed_at 和7项检查。
- scripts/verify-visual-acceptance.py 输出 STATE=visual_acceptance_done。

## baseline_done

- 根文件、三端目录、docs、assets、Skill 与脚本结构齐备。
- 严格模式下没有发布噪音或模板业务残留。
- 该状态由 check-project-baseline.sh 独占。

## validation_done

总验证器必须通过：

- Agent baseline 与全部 Profile 校验
- data/react/micro/plan/implementation 与 data/react/advanced/review/prototype 两条确定性 Profile 选择冒烟
- 前端体验验收契约校验
- 5张风格预览或显式跳过授权、用户确认的视觉方向
- 资产完整性与人工图片验收
- 结构基线
- 中文根 README 与三个子项目 README gate
- 默认与 standalone-infra 两套 Docker Compose 配置

只有 validate-platform-project.sh 可输出 STATE=validation_done 或 STATE=validation_failed。

## frontend_experience_done

这是后续真实 UI 开发门禁，不是初始化状态的组成部分。

实际页面完成后，docs/测试与验收/frontend-experience.json 必须记录：

- 使用的 Profile、范围、reviewer 和 reviewed_at
- 至少一个真实通过的 build 命令
- desktop 与 mobile 浏览器证据
- loading、empty、error、success、disabled、permission、stale-data
- 键盘、焦点、响应式、减少动效、布局稳定、动效清理和大数据策略

scripts/util-verify-frontend-experience.sh 通过后输出 STATE=frontend_experience_done。待开发页面不得用模板或 CI 证据冒充产品验收。

## 退化规则

任一步失败：

- 不向后晋升状态。
- 不使用“完成”措辞。
- 明确报告当前 STATE、失败命令和阻塞原因。
- 修复后重跑失败门禁及其上层总验证器。
