# 图片人工验收清单

机器门禁只能证明图片存在、hash 一致、来源已登记和 README 可引用；本清单负责确认图片内容真实、文字可读、关系正确。

## 风格阶段边界

- `assets/style-previews/` 中的5张低清图只用于选择视觉方向，不登记、不进入正式 README，也不写入 `visual-acceptance.json`。
- 正式验收前必须确认 `verify-style-previews.py` 与 `verify-style-direction.py` 分别输出 `STATE=style_preview_done`、`STATE=style_direction_done`。
- 正式图片必须继承 `assets/style-direction.md`；项目头图遵守 Cover 构图，架构/流程/状态/拓扑遵守 Infographic 信息组织。XHS 卡片和 Comic 叙事图只验收用户已确认的 optional 范围。

## 通用检查

每张 required 图片及任何已生成的 optional 图片都必须逐项通过：

| 机读字段 | 人工检查标准 |
|---|---|
| `content_accuracy` | 项目名、角色、模块、状态和业务能力真实，不虚构功能或指标 |
| `text_readability` | 无乱码、错别字、重叠、截断；README 宽度下可读 |
| `locale_consistency` | `zh-CN` 使用简体中文，`en` 使用英文；中英信息结构一致 |
| `relationship_accuracy` | 流程顺序、箭头方向、系统调用和状态转换正确 |
| `visual_consistency` | 与 `style-direction.md` 的 palette、rendering、typography、mood、text level 一致；同组图片保持统一视觉语言，允许已确认的少量场景布局变化，一图只回答一个问题 |
| `privacy_security` | 无密码、Token、Cookie、真实客户隐私和不应公开的内网信息 |
| `readme_rendering` | README 中不变形、不溢出、不在 fenced code block 中，路径可正常渲染 |

## 5类项目认知图专项检查

1. **项目头图**：名称、核心价值、主要用户和三端协作关系准确，不堆积底层技术。
2. **业务协同流程图**：角色、触发入口、主流程、异常分支、通知与闭环完整。
3. **系统架构图**：front/mobile/server、数据层、外部系统和调用方向符合真实实现；规划项明确标记。
4. **工单状态流转图**：初始、处理中、验收、完成、关闭及异常回退路径完整；非工单项目使用真实核心对象。
5. **部署与集成拓扑图**：访问入口、应用服务、共享/独立基础设施、外部集成和网络边界与部署文件一致。

## 子项目按需图

- UI 图：页面范围真实，导航和关键操作正确，必要的加载、空、错、禁用状态明确。
- 模块图：模块名称与代码一致，职责和依赖方向明确，已实现与规划中模块分开。

## 硬失败

任一情况直接判定 `fail`：内容虚构、关系方向错误、文字不可读、中英信息不一致、泄露敏感信息、未继承已确认视觉方向、用预览图冒充正式资产、用 Mermaid/SVG/HTML 截图冒充最终图、README 无法渲染。

## 留证命令

逐图确认后执行：

```bash
python3 <platform-project-skill>/scripts/record-visual-acceptance.py <项目根> <图片相对路径> \
  --reviewer "<验收人>" --result pass --notes "已按清单逐项确认"
```

发现问题时：

```bash
python3 <platform-project-skill>/scripts/record-visual-acceptance.py <项目根> <图片相对路径> \
  --reviewer "<验收人>" --result fail --failed-check text_readability --notes "移动端节点文字重叠"
```

最终运行 `verify-visual-acceptance.py <项目根>`，必须输出 `STATE=visual_acceptance_done`。
