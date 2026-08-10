# Assets 资产说明

`assets/` 是 `omni-platform` 的统一视觉资产仓，不建议在每个子项目下面重复创建一套独立 `assets/`。

## 设计原则

- 单一真值源：同一张架构图、设计图、流程图只保留一份正式版本。
- 根级统一管理：所有图片都放在根目录 `assets/` 下，避免三端各自复制。
- 按作用域分区：平台总图放 `platform/`，子项目专属图放各自目录。
- README 可直接引用：根 README 用 `./assets/...`，子项目 README 用 `../assets/...`。
- 根 README 必需的项目认知图双语成对生成；子项目图按实际引用语言生成。

## 当前目录约定

```text
assets/
├── style-previews/                  # 5张低清候选与提示词，非正式资产
├── style-direction.template.md      # 用户选择后的视觉方向模板
├── platform/
│   ├── architecture/{zh-CN,en}/
│   ├── cognition/{zh-CN,en}/
│   ├── design/{zh-CN,en}/
│   └── flow/
├── omni-platform-front/
│   ├── screenshots/{zh-CN,en}/
│   └── design/{zh-CN,en}/
├── omni-platform-mobile/
│   ├── screenshots/{zh-CN,en}/
│   └── design/{zh-CN,en}/
└── omni-platform-server/
    ├── architecture/{zh-CN,en}/
    ├── design/{zh-CN,en}/
    └── api/
```

## 使用规则

### 平台级资产

- `cognition/` 固定存放项目头图、业务协同流程、系统架构、工单状态流转、部署与集成拓扑
- `architecture/`、`design/`、`flow/` 存放其他按需平台资产
- 目录：
  - `assets/platform/cognition/`
  - `assets/platform/architecture/`
  - `assets/platform/design/`
  - `assets/platform/flow/`

### 管理端资产

- 放按需生成的管理端 UI、模块图、页面截图和交互稿
- 目录：
  - `assets/omni-platform-front/screenshots/`
  - `assets/omni-platform-front/design/`

### 移动端资产

- 放按需生成的移动端 UI、模块图、页面截图和流程页草图
- 目录：
  - `assets/omni-platform-mobile/screenshots/`
  - `assets/omni-platform-mobile/design/`

### 服务端资产

- 放按需生成的服务端 UI、模块架构图、接口拓扑图和 API 说明图
- 目录：
  - `assets/omni-platform-server/architecture/`
  - `assets/omni-platform-server/design/`
  - `assets/omni-platform-server/api/`

## README 引用示例

### 根目录 README

```md
![系统架构图](./assets/platform/cognition/zh-CN/omni-platform-system-architecture.png)
```

### 管理端 README

```md
![系统架构图](../assets/platform/cognition/zh-CN/omni-platform-system-architecture.png)
```

### 管理端专属截图

```md
![管理端 UI](../assets/omni-platform-front/design/zh-CN/front-ui.png)
```

## 必需与按需资产

正式资产生成前先完成两道门禁：

1. 对同一份 `style-previews/project-overview-brief.md` 生成5张差异明显的 `16:9`、`normal` / `1K` 候选及提示词；展示后等待用户选择。候选不得登记、进入正式 README 或人工视觉验收。
2. 一次性确认视觉选项并由 `style-direction.template.md` 生成 `style-direction.md`。只有 `verify-style-previews.py` 与 `verify-style-direction.py` 分别输出 `style_preview_done`、`style_direction_done` 后，才能登记正式图。

场景路由：项目头图、README Hero、Social Preview 使用 Cover 构图；架构、流程、状态、拓扑、对比和模块关系使用 Infographic 信息组织；XHS 多页卡片和 Comic 叙事图只在明确需要时作为 optional；位图统一由 Codex 原生 `imagegen` 生成。

根 README 必需生成5类项目认知图，每类保留两份：

- 简体中文：`<category>/zh-CN/<filename>.png`
- English：`<category>/en/<filename>.png`

新项目必需生成5类 × 2语言 = 10张图片，并全部登记到 `asset-manifest.json.required`：

- 项目头图
- 业务协同流程图
- 系统架构图
- 工单状态流转图（非工单项目替换为核心业务对象状态图）
- 部署与集成拓扑图

front、mobile、server 的 UI 图与模块图是按需项。只有生成并在子项目 README 引用时，才登记到 `asset-manifest.json.extra`；未产生真实需求时不阻断初始化。

登记按需图时同时记录类型、语言和作用域，例如：

```bash
<platform-project-skill>/scripts/register-asset.sh <项目根> assets/omni-platform-front/design/zh-CN/front-ui.png \
  assets/prompts/subproject-image-prompt-zh-CN.md \
  --image-type front-ui --locale zh-CN --scope front
```

生成和登记后，按 `docs/testing/checklist-图片人工验收.md` 人工确认，再用 `<platform-project-skill>/scripts/record-visual-acceptance.py` 留证。只有 `verify-visual-acceptance.py` 输出 `STATE=visual_acceptance_done` 才能进入最终验证。

## 结论

当前母版推荐方案不是“每个子项目都再建一套独立 assets”，而是：

- 根目录统一一个 `assets/`
- 在 `assets/` 下按 `platform / front / mobile / server` 分区
- 各自 README 通过相对路径引用

这样后续派生真实项目时，结构最稳，也最不容易出现重复文件和路径混乱。

## 作者

- 作者：`xyqierkang@gmail.com`
- GitHub：[https://github.com/qierkang](https://github.com/qierkang)
