# 开发防漂移契约

复用 `karpathy-guidelines` 管范围，`project-verification` 管验证；不另建职责重复的“万能防漂移 Skill”。项目宪章用 Spec Kit，单次任务边界用这里的契约。没有任何 Skill 能保证模型绝不偏离需求。

在仓库自己的 Git 工作树内，将实际需求写成经用户确认或由明确需求直接推导的 JSON，例如 `docs/测试与验收/任务范围.json`：

```json
{
  "goal": "修复已确认的接口缺陷",
  "non_goals": ["不替换框架", "不改变其他接口"],
  "allow_paths": ["server/src/orders/*", "server/tests/orders/*"],
  "forbid_paths": ["*.env", "server/migrations/*"],
  "acceptance": ["运行仓库已有的订单测试，并记录实际命令与结果"]
}
```

路径只是示例，必须改成当前项目真实路径；规则使用区分大小写的 `fnmatch`，`*` 可跨 `/`，禁止无边界的全仓允许规则。禁止路径优先于允许路径。

```bash
python3 scripts/util-verify-task-scope.py init --contract docs/测试与验收/任务范围.json --snapshot tmp/任务范围快照.json
# 执行任务后：
python3 scripts/util-verify-task-scope.py check --contract docs/测试与验收/任务范围.json --snapshot tmp/任务范围快照.json
```

- 基线记录启动时的脏工作树，不把他人的既有改动误算成本次新增改动；进行中的他人改动仍需人工核对。
- 同时检查已跟踪与未忽略的未跟踪文件；被忽略文件、数据库、远端状态、目录权限和 Git 元数据不在覆盖范围。
- 不支持包含子模块的任务范围快照，遇到时明确失败，不能伪称全量检查通过。
- 契约内容变化、越界路径或禁止路径变动会失败；不得改快照、重建基线或扩大白名单来绕过失败。
- 验收命令仍须真实执行。该工具只核验文件范围，不理解业务语义，也不是安全沙箱。
