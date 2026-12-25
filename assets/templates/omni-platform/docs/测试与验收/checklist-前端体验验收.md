# 前端体验验收清单

> UI 实现完成后填写 docs/测试与验收/frontend-experience.json，再运行 scripts/util-verify-frontend-experience.sh。项目初始化阶段只运行 --contract，不得把待开发页面伪装成已验收。

## 1. 产品任务

- 页面主任务、主操作和成功结果清晰。
- 信息层级先结论、再操作、后细节。
- 危险操作明确范围，并提供确认或恢复路径。

## 2. 数据体验

- 数值单位、精度、时区、更新时间和空值语义明确。
- 搜索、筛选、排序、分页、保存视图和重置行为一致。
- 大数据量策略基于真实规模选择分页、虚拟化、聚合或懒加载。
- 图表可比较、可追溯，并提供无障碍摘要或明细入口。

## 3. 状态完整性

逐项验证 loading、empty、error、success、disabled、permission、stale-data；不适用时必须写明原因。

## 4. 响应式与无障碍

- 桌面和移动视口均无非预期横向溢出。
- 键盘路径、焦点可见性、语义标签、对比度和触控热区通过。
- prefers-reduced-motion 下功能和信息不缺失。

## 5. 动效与性能

- CSS 可解决的微交互不引入 GSAP。
- GSAP 动效可中断、可清理，不劫持滚动，不阻塞输入。
- 主要使用 transform 和 opacity，避免非必要布局抖动。
- 重型组件、图表和大量数据具备合理加载策略。

## 6. 证据

至少提供桌面与移动两种真实浏览器证据，保存到项目 screenshots/ 或 assets/<subproject>/screenshots/，并在 JSON 中使用项目相对路径登记。

## 7. 防伪边界

- reviewer 必须是真实人员或明确责任角色。
- ci-fixture 只允许在显式回归环境变量开启时使用，不能进入真实项目验收。
- Profile 名必须存在于项目 manifest；按选择器实际输出登记（生产实现含 ui-interaction-components），不要手写或编造 Profile。
- 浏览器证据必须是项目内 screenshots/ 或 assets/<subproject>/screenshots/ 下的真实文件。
