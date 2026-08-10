# 简体中文架构图提示词

使用 `image_gen` 生成适合 README 展示的横向技术架构图。

```text
仅在项目的 `assets/style-direction.md` 通过校验后，为“{项目名}”生成专业、清晰的技术架构图。所有标题、节点和说明使用简体中文，仅代码标识符保留英文。按 Infographic 信息结构展示经项目核实的用户入口、管理端、移动端、服务端、数据库、缓存、Docker 部署、AI 协作层、文档与 assets 资产层。配色、rendering、构图、字体、mood 与 text level 全部继承视觉方向文件，不使用固定背景或固定蓝绿橙色板，不得虚构关系。最终位图使用 Codex 原生 `imagegen`。
```

保存到对应图片类型的 `zh-CN/` 目录。
