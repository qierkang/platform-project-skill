# WorkBuddy Skill 打包规则

## 普通 Skill

普通 Skill 与专家包是两种不同的上传类型。Skill ZIP 使用以下结构：

```text
{skill-name}/
├── SKILL.md
├── references/   # 可选
├── scripts/      # 可选
└── templates/    # 可选
```

`SKILL.md` 使用 YAML frontmatter + Markdown 正文，至少提供：

- `description`
- `description_zh`
- `description_en`
- `version`
- `author`

当前 WorkBuddy 技能上传页显示只接受 `.zip` 且不超过 3MB；每次打包前应以当前页面为准重新核验。

## 专家包的区别

`.codebuddy-plugin/plugin.json` 是专家包的必需配置文件，不是普通 Skill 包的必需文件。专家包还需要 `avatars/`、`agents/` 等结构，应上传到“专家”入口。

如果把普通 Skill ZIP 上传到专家入口，平台会报告“未找到 `.codebuddy-plugin/plugin.json`”。这表示上传类型与包结构不匹配，不代表 Skill 内容本身解析失败。

## 生成前检查

1. 先确认用户要发布的是 Skill 还是专家。
2. Skill 包根目录使用 `{skill-name}/SKILL.md`，不要混入专家专用目录来伪装兼容。
3. 专家包单独生成 `.codebuddy-plugin/plugin.json`，并按官方专家结构补齐头像与 agents。
4. 运行 `unzip -t`，确认 ZIP 可解压；检查大小、frontmatter 必填字段和敏感信息。
