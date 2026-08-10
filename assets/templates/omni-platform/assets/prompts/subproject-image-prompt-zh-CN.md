# 子项目按需图片提示词（简体中文）

仅当 `assets/style-direction.md` 已通过校验，且对应子项目已有真实页面或稳定模块边界时调用 Codex 原生 `imagegen`。所有正式提示词继承项目视觉方向；UI 采用 Cover/产品展示构图，模块关系采用 Infographic 信息组织。所有标签使用简体中文，代码标识符可保留英文；不得虚构尚未实现的功能。XHS 卡片与 Comic 叙事图仅在用户确认的 optional 范围内启用。

- `front-ui`：管理端关键页面组合图，体现导航、工作区、关键操作及加载/空/错/禁用状态。
- `front-module-map`：管理端页面、状态、API 客户端和共享组件的职责与依赖图。
- `mobile-ui`：移动端关键页面组合图，体现窄屏布局、触控操作、待办/消息/我的等真实入口。
- `mobile-module-map`：移动端页面、状态、API 与设备能力的职责和依赖图。
- `server-ui`：仅当存在真实运维界面、API 控制台或管理页面时生成；没有界面则跳过。
- `server-module-map`：服务端路由、应用服务、领域逻辑、持久化和外部集成的模块边界图。

生成后登记到 `asset-manifest.json.extra`，完成图片人工验收，再更新对应子项目 README。
