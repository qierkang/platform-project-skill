# UI Design Image Prompt

Use this prompt when generating front or mobile UI design drafts with `image_gen`.

## Front UI

```text
标题“{项目名} 管理端 UI 设计稿”。仅展示已实现或已确认的后台首页、侧边导航、顶部状态区、数据卡片、表格、流程操作区和配置入口。风格、背景、色板、rendering、构图、字体与 mood 继承项目 `assets/style-direction.md`，中文标签，适合 README 展示；不得覆盖已选视觉方向，最终位图使用 Codex 原生 `imagegen`。
```

## Mobile UI

```text
标题“{项目名} 移动端 UI 设计稿”。仅展示已实现或已确认的移动首页、待办卡片、审批流程、消息列表、个人中心和底部导航。风格、背景、色板、rendering、构图、字体与 mood 继承项目 `assets/style-direction.md`，中文标签，适合 H5 / Mobile Web 项目 README 展示；不得写死白底手绘，最终位图使用 Codex 原生 `imagegen`。
```

## Required Save Paths

```text
assets/{project-slug}-front/design/front-ui-design-draft.png
assets/{project-slug}-mobile/design/mobile-ui-design-draft.png
```
