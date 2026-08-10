# 项目认知图提示词（简体中文）

仅在 `assets/style-direction.md` 通过校验后，分别生成以下5类横向项目认知图。所有正式提示词继承其中的 palette、rendering、composition、typography、mood、text level、prohibited styles 和 locale rules，不得覆盖已选视觉方向。所有标题、节点和说明使用简体中文，仅代码标识符保留英文。保证 README 宽度下可读，禁止水印、无关装饰和虚构事实。最终位图统一使用 Codex 原生 `imagegen`。

1. `project-hero`：按 Cover 构图逻辑表达项目名称、核心价值、主要用户和三端协同关系，不堆叠技术细节。
2. `business-collaboration-flow`：按 Infographic 的线性/分支流程组织参与角色、触发入口、核心处理步骤、通知与闭环反馈。
3. `system-architecture`：按 Infographic 的结构分解/关系布局展示管理端、移动端、服务端、数据层和外部系统边界及调用方向。
4. `ticket-status-flow`：按 Infographic 的线性或循环流转布局展示真实状态及异常回退路径；若项目不用“工单”，替换为本项目的核心业务对象。
5. `deployment-integration-topology`：按 Infographic 的拓扑/等距关系布局展示访问入口、应用服务、共享或独立基础设施、外部集成和网络边界。

同一项目的5张图必须保持统一视觉语言，但每张图只表达一个认知问题。
