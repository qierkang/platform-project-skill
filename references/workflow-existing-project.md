# Existing Project Upgrade Workflow

Use this workflow when the target directory already contains a project.

Do not use this route for a copied public repository that the user wants to rename,
rebrand, productize, publish, or upgrade into a public-facing project. Use
`references/workflow-open-source-fork.md` instead.

## Goal

Add an AI collaboration and handoff layer without changing the existing project shape.

## Required First Reads

- `references/non-invasive-upgrade.md`
- `references/upgrade-safety.md`
- `references/docs-structure-rules.md`
- `references/readme-rules.md`
- `references/assets-rules.md`
- `references/image-orchestration.md`
- `references/graphify-rules.md`
- `references/codebase-memory-rules.md`（仅在用户明确要求项目级代码图谱时）

## Steps

1. Inspect the target project with `scripts/inspect-project.sh <project-path>`.
2. Determine project shape:
   - single repository
   - front/back split
   - monorepo
   - multi-service family
   - existing template-derived project
3. Identify existing files:
   - README
   - AGENTS
   - CLAUDE
   - assets
   - docs
   - graphify-out
   - Docker or deployment entry
4. Build an upgrade plan before editing. Prefer additions over rewrites.
   - If the plan includes public README polish, project rebranding, or UI productization,
     switch to `workflow-open-source-fork.md`.
   - If the requested deliverable is a wireframe, high-fidelity HTML prototype, or design-system preview, use the bundled `baoyu-design-prototyping` workflow and write only under the target's `docs/架构与设计/原型/`. Do not install project Skills or modify production source unless separately requested.
   - If the requested deliverable is production UI implementation, preserve the existing framework and route to its normal frontend workflow; do not copy prototype HTML into source.
   - If the user asks to establish project principles, first run `scripts/ensure-spec-kit.sh <project-path>` and follow `references/spec-kit-rules.md`; constitution work stops before business-code changes.
5. Add missing AI handoff files:
   - `AGENTS.md`
   - `CLAUDE.md`
   - `START-HERE.md`
   - `docs/方案与交接/AI治理记录/report-老项目AI能力升级.md`
   - When Spec Kit is requested, add `.specify/` and both agent integrations through `scripts/ensure-spec-kit.sh`; preserve any existing Spec Kit artifacts.
   - Review the complete plan, then apply with identical flags plus `--apply --expect-plan <PLAN_ID>`; without `--apply` no upgrade takes place.
   - Full project-local Skill migration requires `--with-agent-skills`. Preserve custom files; unresolved ownership or Profile conflicts stop the upgrade. Do not bump generator.version for documentation-only upgrades.
6. Enhance README only when safe:
   - If README is missing, create a complete README.
   - If README exists, preserve existing business content and append missing sections.
   - If a full rewrite is needed, ask or create a backup first.
7. Add assets only when requested or clearly required; the upgrade script remains opt-in through `--with-assets`:
   - `assets/platform/architecture/`
   - `assets/platform/design/`
   - `assets/platform/flow/`
   - project-specific subfolders when needed
8. Before any formal image, run the image orchestration gate for the approved scope:
   - write one verified project-overview brief;
   - generate and show five low-cost hero previews, then wait for user selection (unless the current request explicitly skips previews);
   - complete one-time visual confirmation and `assets/style-direction.md`;
   - require `STATE=style_preview_done` and `STATE=style_direction_done`.
9. Generate final visual assets with Codex-native `imagegen` only for the approved scope and reference them from README.
   - A full cognition upgrade uses the five Simplified Chinese root cognition types.
   - Subproject UI and module images remain optional.
   - XHS card series and Comic narratives remain optional and require a matching content need.
   - Every generated image must be registered and pass hash-bound human visual acceptance.
10. Generate or refresh graphify only when it helps codebase understanding. Run doctor first and build explicitly; never add an automatic hook.
11. If the user explicitly requests code graph enablement, draft a project-local plan from `codebase-memory-rules.md`; do not install or index by default.
12. Run the baseline checker and applicable locale-aware README gates.
    - Use `scripts/check-project-baseline.sh --existing <project-path>` for existing projects.
    - Treat existing `node_modules`, `dist`, or `.DS_Store` as cleanup recommendations, not automatic deletion targets.
    - Require the current upgrade receipt to be `verified`; ignored outputs mean a partial upgrade, not full completion. The existing-mode baseline checker remains advisory.
13. When publishing a new public GitHub repository, use the two-phase release in `references/github-publish.md`:
    - publish the validated baseline first;
    - configure About, Topics, and Homepage;
    - run `scripts/add-star-history.sh <project-path> <owner>/<repo>`;
    - validate again and push a second `docs: add Star History` commit.

## Output Contract

Existing project upgrades should produce:

- A concise upgrade report
- Missing AI handoff files
- Renderable README images when visual assets are added
- A clear list of intentionally unchanged areas
- A risk list for future work

## Stop Conditions

Stop and ask before:

- Moving or renaming source directories
- Replacing framework/build/deployment systems
- Formatting the entire repository
- Deleting existing documentation or scripts
- Overwriting an existing README without backup
