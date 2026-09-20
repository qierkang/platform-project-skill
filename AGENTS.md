# Platform Project Skill Agents Rules

## Role

Use this skill to initialize platform projects or upgrade existing projects with an AI handoff layer.

## Mandatory Rules

1. Classify the target as new project, existing project, or base-derived project before editing.
2. For new projects, prefer the bundled `assets/templates/omni-platform/` template.
3. For existing projects, apply `references/non-invasive-upgrade.md` before writing files.
4. Do not alter existing source structure, build tools, business names, or technology stack during old project upgrades.
5. Generate final visual assets with Codex-native `imagegen`; do not fake final images with Mermaid, SVG, HTML, screenshots, or local scripts.
6. README display images must use direct Markdown image syntax, not fenced code blocks.
7. Run `scripts/validate-platform-project.sh` before completing a new-project initialization.
8. New-project templates must keep Codex project Skills in `.agents/skills/` and pass `scripts/util-verify-agent-skills.sh --baseline`.
9. Required and generated optional images must pass the recorded human visual acceptance gate before initialization is reported complete.
10. Bundled UI capabilities must use deterministic project Profiles, pinned vendor provenance, project-local Handoff output, opt-in Ant Design/GSAP dependencies, and no upstream provider hooks or Headroom integration.
11. Before formal raster assets, use `references/image-orchestration.md`: route scene planning through the relevant Baoyu capability, produce five low-cost previews, wait for user selection, record `style-direction.md`, and render final bitmaps with Codex-native `imagegen`.
12. Generated projects are Chinese-only by default: keep one Simplified Chinese README and five `zh-CN` required cognition images; do not generate an English README, English prompts, or English image variants.
13. Generated projects must be self-contained across computers: their Skill manifest declares `project-local-only`, disables automatic global fallback, and permits global Skills only when the user explicitly names one.
14. Spec Kit is the default governance route for complex project direction and feature work. Read `references/spec-kit-rules.md` before routing.
15. Natural-language triggers MUST be honored: project-principle requests run constitution-only; planning requests stop after specify/plan/tasks; implementation requests require explicit wording and end with converge.
16. For an existing project, run `scripts/ensure-spec-kit.sh <path>` only when the user requests project principles, Spec Kit initialization, or a project constitution. Preserve existing `.specify/` artifacts and business code.

## Reading Order

1. `SKILL.md`
2. Route-specific workflow under `references/`
3. Rule references needed for the task
4. Scripts only when executing or patching automation

## Output Boundaries

- New project output belongs in the target project directory.
- Existing project upgrade output belongs inside the existing project directory.
- Skill maintenance output belongs inside this skill directory.

## Author

- `xyqierkang@gmail.com`
- `https://github.com/qierkang`
