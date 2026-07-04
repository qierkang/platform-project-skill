# Open Source Fork / Productized Copy Workflow

Use this workflow when the user asks to download, clone, or copy a public
repository into a new project name and then rebrand, productize, upgrade the UI,
prepare an open-source README, or generate bilingual README assets.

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
- `references/graphify-rules.md`
- `references/upgrade-report-template.md`

## Trigger Signals

Switch from `existing` to this route when any of these are true:

- The user says "download / clone / copy this GitHub project into a new project".
- The target path is a new renamed directory that contains upstream code.
- The user asks for a fun/new project name, UI upgrade, productized version, or public README.
- The user expects default Chinese README, full English README, top introduction image, or bilingual images.
- The work is intended to become a new public/open-source repository.

## Steps

1. Inspect the copied target with `scripts/inspect-project.sh <project-path>`.
2. Run `scripts/upgrade-existing-project.sh <project-path> --with-assets --with-platform-docs`
   to add the AI handoff layer without touching source shape.
3. Analyze upstream logic and write a concise source/logic report under `docs/`.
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
6. Add `docs/README_en.md` as a full English counterpart with equivalent structure.
7. Generate README visual assets with `image_gen`:
   - `assets/social-preview.png` for Chinese README;
   - an English social preview such as `assets/social-preview-en.png`;
   - localized `zh-CN` and `en` copies of architecture/design/flow images;
   - keep `assets/social-preview.png` under 1 MiB.
8. Register every README image with `scripts/register-asset.sh`.
9. Run graphify when the copied project has meaningful source.
10. Validate in order:
    - project build/test command when known;
    - `scripts/verify-assets.sh <project-path>`;
    - `scripts/check-open-source-readme.sh <project-path>`;
    - `scripts/check-project-baseline.sh --existing --open-source <project-path>`;
    - `~/.claude/scripts/readme-gate.py --readme <project-path>/README.md`;
    - `~/.claude/scripts/readme-gate.py --readme <project-path>/docs/README_en.md`.

## Output Contract

The handoff must list:

- upstream repository and attribution status;
- new project path and chosen name;
- README language structure;
- bilingual image table with paths and hashes;
- validation commands and exact STATE lines;
- intentionally unchanged source/build/deployment areas;
- network/API/privacy risks if the upgrade adds detection features.

## Stop Conditions

Stop and ask before:

- removing upstream attribution or license text;
- changing package namespaces or published package identity;
- replacing the framework/build/deployment system;
- publishing, pushing, or configuring a remote GitHub repository.
