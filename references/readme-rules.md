# README Rules

## Template Sources

Follow the shared README style and gate:

- `platform-project-skill/README.md` — canonical open-source README exemplar for local rewrites
- `references/readme-open-source-style.md` — exact structure/style rules extracted from the exemplar
- `wiki/topics/README生成模板规范.md`
- `wiki/references/README生成规则模板.md`
- `wiki/references/README标准母版成品.md`
- `scripts/readme-gate.py`

## Required Behavior

- Generate a complete, practical README, not a minimal stub.
- For open-source forks or productized copies of public repositories, do not leave the upstream README as the primary body with a short new preface. Rebuild the root README in the canonical open-source structure, default to Simplified Chinese, and preserve upstream content through attribution, acknowledgements, license notes, or a separate docs reference.
- When the request is README rewrite/refactor/open-source polish, MUST load `references/readme-open-source-style.md` and follow the `platform-project-skill/README.md` structure. Do not omit hero, nav, badges, main image, pain-point section, English summary, comparison table, workflow overview, quick start, modules, tech stack, architecture, directory, command reference, development guide, validation, status, FAQ, contribution, version, acknowledgements, Star History, license, and author unless the project truly lacks the verified public data for that section.
- Open-source README rebuilds MUST include a full-width social preview image near the top. If the target project lacks `assets/social-preview.*`, run the style preview/direction gate, plan the image with Cover rules, render it with Codex-native `imagegen`, save its prompt and image under `assets/`, reference it from README, and register it in `assets/asset-manifest.json` when present.
- `assets/social-preview.png` MUST be smaller than 1 MiB (`1048576` bytes). If `image_gen` produces a larger PNG, compress or regenerate it before registration, validation, commit, or GitHub upload.
- Preserve real existing content for old projects.
- Include author information:
  - `xyqierkang@gmail.com`
  - `https://github.com/qierkang`
- Use direct image syntax for display images:
  - Correct: `![系统架构图](./assets/platform/cognition/zh-CN/example-system-architecture.png)`
  - Incorrect for display: fenced `md` code block wrapping the image syntax
- Default to a Simplified Chinese root `README.md`.
- Add `docs/README_en.md` and link it from the root language navigation.
- `docs/README_en.md` must be a complete English counterpart, not a short summary. Keep the same open-source README structure as the root README: social preview, hero, nav, badges, main image, pain points, overview, features, comparison, workflow, quick start, modules, tech stack, architecture, directory, command reference, development guide, validation, status, FAQ, contribution, version, acknowledgements, Star History, license, and author.
- Reference `zh-CN` images from Chinese README files and `en` images from the English README.
- New platform root READMEs require five project cognition image types in both locales. Subproject UI and module images remain optional until actually needed and referenced.
- Avoid fallback phrases such as `Original README follows` in a rebuilt public README. They are a smell that the README was appended rather than rebuilt. Put upstream details under `致谢` / `Acknowledgements`, `许可证` / `License`, or a dedicated documentation page.
- For public GitHub repositories, configure repo About metadata after push with `gh repo edit`: description, Topics, and Homepage URL. The Homepage URL should normally be the repository URL itself, e.g. `https://github.com/<owner>/<repo>`, so the GitHub About sidebar shows the clickable link.
- When the GitHub repository does not exist yet, keep the Star History section but do not invent a live chart URL. Publish first, then run `scripts/add-star-history.sh <project-path> <owner>/<repo>`, validate both READMEs again, and push the Star History change as a second commit.

## Root README Image Paths

Use:

```text
./assets/...
```

## Subproject README Image Paths

Use:

```text
../assets/...
```

## Open Source Baseline Files

When a project is intended to be published publicly on GitHub, the README is not enough.
The following baseline files MUST exist (the new-project template ships them; existing-project
upgrades should add the missing ones):

- `LICENSE` — MIT by default. Bundled in `assets/templates/omni-platform/LICENSE`; new projects
  inherit it automatically. `check-project-baseline.sh` FAILs a new project that lacks it.
- `.gitignore` — ignore `.DS_Store`, `node_modules/`, `dist/`, real `.env` files, editor dirs.
- `CONTRIBUTING.md` — contribution guide with local validation steps and a pre-PR checklist.
- `CHANGELOG.md` — follow Keep a Changelog + Semantic Versioning.
- `.github/workflows/ci.yml` — at minimum run `bash -n` on scripts and the README gate.
- `.github/ISSUE_TEMPLATE/` — bug and feature templates lower the contribution barrier.
- Required English documentation at `docs/README_en.md`; optional Traditional Chinese documentation
  at `docs/README_zh-tw.md`. Keep working cross-links from the root README navigation.

Before publishing, run a release-safety scan: no hardcoded secrets, no real `.env`, no noise
files (`.DS_Store` / `node_modules` / `dist`), and no internal business names or absolute user
paths leaking outside governance/clean-up records.

## Validation

Run:

```bash
python3 scripts/readme-gate.py --readme README.md
python3 scripts/readme-gate.py --profile en-project --readme <project-path>/docs/README_en.md
```

If the project has subproject README files, run the same gate for each one.
When `docs/README_en.md` exists, inspect it for structural parity with the root README; do not treat a short English abstract as a valid English README.
For public GitHub release, verify the repository metadata too:

```bash
gh repo view <owner>/<repo> --json description,homepageUrl,repositoryTopics
```

After the first successful public push:

```bash
scripts/add-star-history.sh <project-path> <owner>/<repo>
python3 scripts/readme-gate.py --readme <project-path>/README.md
python3 scripts/readme-gate.py --readme <project-path>/docs/README_en.md
```
