#!/usr/bin/env python3
"""Non-invasive project upgrade. The default is a complete, read-only target plan."""
from __future__ import annotations

import argparse
import json
from pathlib import Path
import re
import subprocess
import sys

from project_safety import Plan, Project, SafetyError, digest, encoded, rollback

ROOT = Path(__file__).resolve().parent.parent
TEMPLATE = ROOT / "assets/templates/omni-platform"
DOCS = {
    "正式需求文档": "当前有效需求、范围与变更记录。",
    "架构与设计": "架构、接口、配置、UI 与原型。",
    "部署与运维": "部署、环境、发布和运行维护资料。",
    "测试与验收": "测试、审查与验收证据。",
    "方案与交接": "专项方案、AI 治理和阶段交接材料。",
    "历史归档": "旧需求、旧报告和只读参考，不作为当前真值。",
    "维护脚本": "文档生成、校验与索引维护；运行脚本仍放根级 scripts/。",
}
REPORT = "docs/方案与交接/AI治理记录/report-老项目AI能力升级.md"
HELPERS = ("ensure-spec-kit.sh", "spec_kit_bootstrap.py", "project_safety.py")
SKILL_SCRIPTS = ("util-verify-agent-skills.sh", "util-select-agent-profiles.sh", "util-verify-task-scope.py", "util-verify-frontend-experience.sh")
ROUTE = """
## Spec Kit 自然语言路由

- “梳理项目原则 / 定项目方向 / 建立项目宪章”：只执行 constitution，随后停止，不改业务代码。
- “按项目规范规划”：执行 specify → plan → tasks，默认停在任务清单。
- “按项目规范实现”：在明确授权后执行 implement → converge，并保留验证证据。
- 首次启用先运行 `bash scripts/ensure-spec-kit.sh .` 查看计划，审核后加 `--apply --expect-plan <PLAN_ID>`。
- 不覆盖已有 constitution、spec、plan、tasks；不把规划请求升级成实施授权。
"""
SAFETY = """
## 开发边界与数据库迁移

- 升级与 Spec Kit 入口默认只计划；使用相同选项加 `--apply --expect-plan <PLAN_ID>` 才应用，不能把预演输出当安装成功。
- 修改前明确目标、非目标、允许路径、验收证据；越界先停止并确认，不用“顺手优化”扩大范围。
- 有 `scripts/util-verify-task-scope.py` 时先创建任务范围快照，收尾必须校验实际改动。
- 数据库变更使用项目现有唯一迁移体系；已有 Alembic / Prisma / Drizzle / Flyway / Liquibase 时禁止另建平行真值。
- 新增迁移随代码提交，拉取后先检查版本/多头/破坏性变更，再在明确的 local/dev 数据库执行。
- 禁止把安装 Skill、生成目录或 `--with-agent-skills` 当作生产数据库写入授权。
"""


def version():
    return re.search(r'^  version: "([^"]+)"', (ROOT / "SKILL.md").read_text(), re.M)[1]


def managed_sources():
    for source in sorted((TEMPLATE / ".agents").rglob("*")):
        if source.is_symlink():
            raise SafetyError("bundled Skills must not contain symlinks")
        if source.is_file() and source.name != "manifest.json":
            yield source.relative_to(TEMPLATE).as_posix(), source
    for script in SKILL_SCRIPTS:
        yield "scripts/" + script, TEMPLATE / "scripts" / script


def install_skills(plan: Plan):
    project = plan.project
    manifest_name = ".agents/skills/manifest.json"
    before, content = project.read(manifest_name)
    old = json.loads(content) if content else {}
    if old and old.get("generator", {}).get("name") != "platform-project-skill":
        raise SafetyError("existing Skill manifest has another owner; manual merge required")
    registry_name = ".agents/platform-managed.json"
    _, installed = project.read(registry_name)
    recorded = json.loads(installed).get("files", {}) if installed else {}
    baselines = [json.loads(p.read_bytes())["files"] for p in (ROOT / "assets/upgrade-baselines").glob("*.json")]
    _, package = project.read("package.json")
    slug = json.loads(package).get("name", "") if package else ""
    if not isinstance(slug, str) or not re.fullmatch(r"[a-z0-9][a-z0-9-]*-platform", slug):
        slug = ""

    def known(name, state, data):
        if state.get("sha256") == recorded.get(name):
            return True
        candidates = {state.get("sha256")}
        if slug and data:
            # Recognize only the exact substitutions made by create-platform-project.sh.
            normalized = data
            for suffix in ("front", "mobile", "server"):
                normalized = normalized.replace((slug[:-9] + "-" + suffix).encode(), ("omni-platform-" + suffix).encode())
            normalized = normalized.replace(slug.encode(), b"omni-platform")
            candidates.add(digest(normalized))
        return any(baseline.get(name) in candidates for baseline in baselines)

    hashes = dict(recorded)
    for name, source in managed_sources():
        if project.ignored(name):
            raise SafetyError(f"required Skill component is ignored: {name}")
        state, data = project.read(name)
        wanted = source.read_bytes()
        if data is not None and data != wanted and not known(name, state, data):
            raise SafetyError(f"customized managed file; preserve and manually merge before upgrading: {name}")
        mode = source.stat().st_mode & 0o777
        plan.file(name, wanted, mode, overwrite=True)
        hashes[name] = digest(wanted)

    current = json.loads((TEMPLATE / manifest_name).read_bytes())
    # Keep unknown project fields, custom Skills and Profiles; known routing becomes current.
    merged = {**old, **current}
    merged["baseline"] = list(dict.fromkeys(current["baseline"] + old.get("baseline", [])))
    merged["profiles"] = {**old.get("profiles", {}), **current["profiles"]}
    for key, profile in old.get("profiles", {}).items():
        if key in current["profiles"] and profile != current["profiles"][key]:
            raise SafetyError(f"customized Profile needs a manual merge: {key}")
    discovered = []
    skill_root = project.root / ".agents/skills"
    if project.directory(".agents/skills")["kind"] != "missing":
        for path in sorted(skill_root.iterdir()):
            if path.is_symlink():
                raise SafetyError("Skill symlink needs manual review: " + path.name)
            if path.is_dir():
                discovered.append(path.name)
    declared = set(merged["baseline"])
    for profile in merged["profiles"].values():
        declared.update(profile["skills"])
    merged["optional_skills"] = sorted((set(current["optional_skills"]) | set(old.get("optional_skills", [])) | set(discovered)) - declared)
    merged["generator"]["version"] = version()
    merged["upgraded_from"] = old.get("upgraded_from", old.get("generator", {}).get("version"))
    if project.ignored(manifest_name) or project.ignored(registry_name):
        raise SafetyError("Skill manifest or ownership registry is ignored")
    plan.file(manifest_name, encoded(merged), overwrite=True)
    plan.file(registry_name, encoded({"schema_version": 1, "version": version(), "files": hashes}), overwrite=True)
    evidence_dir = "docs/测试与验收"
    if project.read(evidence_dir + "/frontend-experience.json")[1] is None and project.read("docs/testing/frontend-experience.json")[1] is not None:
        evidence_dir = "docs/testing"
    for name in ("frontend-experience.json", "checklist-前端体验验收.md"):
        relative = evidence_dir + "/" + name
        if project.ignored(relative):
            raise SafetyError("required experience contract is ignored: " + relative)
        plan.file(relative, (TEMPLATE / "docs/测试与验收" / name).read_bytes())


def append_block(plan, name, initial, blocks):
    if plan.project.ignored(name):
        plan.file(name, initial)
        return
    state, data = plan.project.read(name)
    text = data.decode() if data is not None else initial
    text = text.replace(
        "- 首次启用时运行 `scripts/ensure-spec-kit.sh <project-path>`；不覆盖已有 `.specify/`、spec、plan、tasks、constitution。",
        "- 首次启用先运行 `scripts/ensure-spec-kit.sh <project-path>` 审计划，再以相同入口加 `--apply --expect-plan <PLAN_ID>` 应用；保留已有规格与宪章。",
    )
    for heading, block in blocks:
        if heading not in text:
            text = text.rstrip() + "\n" + block
    plan.file(name, text, state.get("mode", 0o644), overwrite=True)


def build(args, project):
    plan = Plan(project, "existing-project-upgrade", version())
    legacy = "docs/ai-upgrade/report-老项目AI能力升级.md"
    report = legacy if project.read(legacy)[1] is not None and project.read(REPORT)[1] is None else REPORT
    report_dir = report.rsplit("/", 1)[0]
    lang = "现有技术栈；阅读 README 与实际构建配置，不猜测命令"
    for marker, label in (("package.json", "Node.js"), ("pom.xml", "Java/Maven"), ("build.gradle", "Java/Gradle"), ("go.mod", "Go"), ("pyproject.toml", "Python"), ("Cargo.toml", "Rust")):
        if project.read(marker)[1] is not None:
            lang = label
            break
    initial = f"# AI 项目接手规则\n\n先读 README.md、START-HERE.md 与最近的 AGENTS.md。\n\n## 语言/技术栈\n\n{lang}。\n\n保留现有源码、框架、构建工具、业务命名与部署方式；禁止无授权重命名或全仓格式化。\n"
    append_block(plan, "AGENTS.md", initial, [("## Spec Kit 自然语言路由", ROUTE), ("## 开发边界与数据库迁移", SAFETY)])
    claude = ".claude/CLAUDE.md" if project.read(".claude/CLAUDE.md")[1] is not None else "CLAUDE.md"
    append_block(plan, claude, "# AI 项目接手\n\n先读 README.md、AGENTS.md、START-HERE.md。保留原技术栈与业务结构。\n", [("## Spec Kit 自然语言路由", ROUTE), ("## 开发边界与数据库迁移", SAFETY)])
    plan.file("START-HERE.md", f"# 从这里开始\n\n1. README.md\n2. AGENTS.md\n3. {claude}\n4. {report}\n\n本次只升级 AI 接手层；业务代码、数据库与部署状态未经验证。\n")
    # Existing helper scripts are updated only when their exact known baseline matches.
    baseline = json.loads((ROOT / "assets/upgrade-baselines/helpers-0.8.0.json").read_bytes())["files"]
    registry_name = ".agents/platform-managed.json"
    _, registry_bytes = project.read(registry_name)
    recorded = json.loads(registry_bytes).get("files", {}) if registry_bytes else {}
    for name in HELPERS:
        relative = "scripts/" + name
        if project.ignored(relative):
            plan.file(relative, b"")
            continue
        before, old = project.read(relative)
        source = ROOT / relative
        overwrite = old is None or digest(old) in (baseline.get(relative), recorded.get(relative)) or old == source.read_bytes()
        if old is not None and not overwrite:
            raise SafetyError(f"customized helper must be merged manually: {relative}")
        plan.file(relative, source.read_bytes(), source.stat().st_mode & 0o777, overwrite=True)
    plan.file(report_dir + "/spec-kit-rules.md", (ROOT / "references/spec-kit-rules.md").read_bytes())
    plan.file(report_dir + "/upgrade-safety.md", (ROOT / "references/upgrade-safety.md").read_bytes())
    if args.with_agent_skills:
        install_skills(plan)
    if args.with_platform_docs:
        for category, description in DOCS.items():
            plan.directory("docs/" + category)
            plan.file(f"docs/{category}/README.md", f"# {category}\n\n{description}\n")
        for sub in ("架构与设计/架构", "架构与设计/接口", "架构与设计/配置", "架构与设计/原型", "部署与运维/发布记录", "测试与验收/控制", "方案与交接/方案文档", "方案与交接/交接记录"):
            plan.directory("docs/" + sub)
        plan.file("docs/README.md", "# 项目文档导航\n\n" + "\n".join(f"- [{key}]({key}/README.md)：{value}" for key, value in DOCS.items()) + "\n\n已有目录保持原位，不自动迁移、重命名或删除。\n")
    if args.with_assets:
        for sub in ("architecture", "design", "flow"):
            plan.directory("assets/platform/" + sub)
        plan.directory("assets/style-previews/prompts")
        for name in ("style-previews/README.md", "style-previews/project-overview-brief.template.md", "style-direction.template.md", "style-previews/manifest.json"):
            data = (TEMPLATE / "assets" / name).read_bytes()
            if name.endswith(".json"):
                content = json.loads(data)
                content["project_slug"] = project.root.name
                data = encoded(content)
            plan.file("assets/" + name, data)
        plan.file("assets/asset-manifest.json", encoded({"schema_version": 1, "project_slug": project.root.name, "generated_at": None, "required": [], "extra": []}))
        plan.file("assets/visual-acceptance.json", encoded({"schema_version": 1, "project_slug": project.root.name, "updated_at": None, "entries": []}))
    if args.with_spec_kit:
        from spec_kit_bootstrap import prepare
        prepare(plan)
    registry = json.loads(plan.payloads[registry_name]) if registry_name in plan.payloads else {"schema_version": 1, "version": version(), "files": recorded}
    for name in HELPERS:
        relative = "scripts/" + name
        if relative in plan.payloads:
            registry["files"][relative] = digest(plan.payloads[relative])
    if registry["files"]:
        if project.ignored(registry_name):
            raise SafetyError("helper ownership registry is ignored; refusing an untracked helper update")
        plan.file(registry_name, encoded(registry), overwrite=True)
    report_text = "# 老项目 AI 能力升级报告\n\n## 本次计划\n\n" + "\n".join(f"- `{entry['action']}` `{entry['path']}`" for entry in plan.document()["entries"])
    report_text += "\n\n本报告记录计划动作，不代替验收：同目录 `升级事务/*/receipt.json` 的 `state=verified` 才证明执行及逐文件校验通过。保留的旧报告不是本次证据。\n\n## 边界\n\n不改业务源码、不连接数据库、不执行迁移、不发布。忽略项会跳过，必需的 Skill 组件被忽略则阻断。失败按回执恢复文件；空目录和审计回执保留；后续人工改动不会被回滚覆盖。\n"
    plan.file(report, report_text, overwrite=args.refresh_report)
    return plan, report_dir


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("project", type=Path)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--apply", action="store_true")
    mode.add_argument("--dry-run", action="store_true")
    for name in ("agent-skills", "spec-kit", "assets", "platform-docs"):
        parser.add_argument("--with-" + name, action="store_true")
    parser.add_argument("--refresh-report", action="store_true")
    parser.add_argument("--expect-plan")
    parser.add_argument("--rollback", metavar="RECEIPT")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    project = Project(args.project)
    try:
        if args.rollback:
            rollback(project, args.rollback)
            print("STATE=rolled_back")
            return
        plan, report_dir = build(args, project)
        document = plan.document()
        if args.json:
            print(encoded(document).decode(), end="")
        else:
            print("PLAN_ID=" + document["plan_id"])
            for item in document["entries"]:
                print(item["action"].upper() + " " + item["path"])
        if not args.apply:
            if not args.json:
                print("STATE=planned (no target writes)")
            return
        def validate():
            if args.with_agent_skills:
                result = subprocess.run(["bash", str(project.root / "scripts/util-verify-agent-skills.sh")], cwd=project.root, capture_output=True, text=True)
                if result.returncode:
                    raise SafetyError("installed project Skills failed validation; transaction will roll back")
                result = subprocess.run(["bash", str(project.root / "scripts/util-verify-frontend-experience.sh"), "--contract"], cwd=project.root, capture_output=True, text=True)
                if result.returncode:
                    raise SafetyError("installed experience contract failed validation; transaction will roll back")
        receipt = plan.apply(report_dir + "/升级事务", expected_id=args.expect_plan, validator=validate)
        state = "upgrade_partial" if any(item["action"] == "skip" for item in document["entries"]) else "upgrade_done"
        print("RECEIPT=" + receipt + "\nSTATE=" + state)
    finally:
        project.close()


if __name__ == "__main__":
    try:
        main()
    except (SafetyError, OSError, ValueError, subprocess.SubprocessError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        sys.exit(1)
