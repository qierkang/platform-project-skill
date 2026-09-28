# Open Source Fork / Productized Copy Workflow

Use this workflow when the user asks to download, clone, or copy a public
repository into a new project name and then rebrand, productize, upgrade the UI,
prepare a Simplified Chinese open-source README and its visual assets.

## Goal

Create a public-facing upgraded project while preserving upstream attribution and
license boundaries. This is not the same as a conservative production-code
handoff: the root README and README assets are part of the product surface and
must follow the open-source README baseline.

## Required First Reads

- `references/non-invasive-upgrade.md`
- `references/readme-rules.md`
- `references/readme-open-source-style.md`
- `references/assets-rules.md`
- `references/image-orchestration.md`
- `references/graphify-rules.md`
- `references/upgrade-report-template.md`

## Trigger Signals

Switch from `existing` to this route when any of these are true:

- The user says "download / clone / copy this GitHub project into a new project".
- The target path is a new renamed directory that contains upstream code.
- The user asks for a fun/new project name, UI upgrade, productized version, or public README.
- The user expects a complete Simplified Chinese README, top introduction image, or productized visual assets.
- The work is intended to become a new public/open-source repository.

## Steps

1. Inspect the copied target with `scripts/inspect-project.sh <project-path>`.
2. Review `scripts/upgrade-existing-project.sh <project-path> --with-assets --with-platform-docs`, then use identical options plus `--apply --expect-plan <PLAN_ID>` to apply the approved plan.
   to add the AI handoff layer without touching source shape.
3. Analyze upstream logic and write a concise source/logic report under `docs/`.
   - When UI productization needs a new direction, first route `artifact=prototype` through the bundled Baoyu Design adaptation, compare 3-5 HTML directions, and wait for selection.
   - After approval, route `artifact=implementation` back to the copied repository's real framework. Prototype files stay under `docs/架构与设计/原型/` and never replace production source or formal README images.
4. Preserve upstream attribution:
   - keep `LICENSE` and original copyright notices;
   - link the upstream repository in README acknowledgements and license sections;
   - do not present upstream work as original authorship.
5. Rebuild the root `README.md` using `references/readme-open-source-style.md`:
   - root README defaults to Simplified Chinese;
   - include a full-width social preview near the top;
   - include centered hero, nav, badges, main visual, comparison, workflow, quick start,
     modules, tech stack, architecture, directory, commands, development guide,
     validation, status, FAQ, contribution, version, acknowledgements, Star History,
     license, and author;
   - do not use `Original README follows` as a substitute for restructuring.
6. Keep the README and generated visual content in Simplified Chinese; do not create `docs/README_en.md` or English image variants.
7. Before formal README images, write the project overview brief, generate/show five low-cost `16:9` hero previews, wait for selection, confirm all visual dimensions once, and write `assets/style-direction.md`. Require `style_preview_done` and `style_direction_done`; only a current-request explicit opt-out may use the recorded skip path.
8. Generate Simplified Chinese README visual assets with Codex-native `imagegen` and saved prompts inheriting `style-direction.md`:
   - `assets/social-preview.png` for Chinese README;
   - `zh-CN` architecture/design/flow images only;
   - keep `assets/social-preview.png` under 1 MiB.
   - route cover/social assets through Cover planning and diagrams through Infographic planning;
   - keep XHS card series and Comic narratives optional.
9. Register every README image with `scripts/register-asset.sh`.
10. Run graphify when the copied project has meaningful source.
11. Validate in order:
    - `scripts/verify-style-previews.py <project-path>`;
    - `scripts/verify-style-direction.py <project-path>`;
    - project build/test command when known;
    - `scripts/verify-assets.sh <project-path>`;
    - `scripts/check-open-source-readme.sh <project-path>`;
    - `scripts/check-project-baseline.sh --existing --open-source <project-path>`;
    - `python3 scripts/readme-gate.py --readme <project-path>/README.md`;

## Output Contract

The handoff must list:

- upstream repository and attribution status;
- new project path and chosen name;
- README language structure;
- Chinese image table with paths and hashes;
- validation commands and exact STATE lines;
- intentionally unchanged source/build/deployment areas;
- network/API/privacy risks if the upgrade adds detection features.

## Stop Conditions

Stop and ask before:

- removing upstream attribution or license text;
- changing package namespaces or published package identity;
- replacing the framework/build/deployment system;
- publishing, pushing, or configuring a remote GitHub repository.

## 0.9.0 执行边界

升级、Spec Kit 与母版同步默认只计划。审核后使用相同选项加 `--apply --expect-plan <PLAN_ID>`；完整项目 Skills 迁移另加 `--with-agent-skills`。操作与恢复契约见 `references/upgrade-safety.md`。
