# Assets Rules

## Principle

Use one root-level `assets/` directory as the visual asset source of truth. Do not create duplicated `assets/` directories inside each subproject unless the existing project already requires that layout.

## Required Image Types for New Platform Projects

- Project hero
- Business collaboration flow
- System architecture
- Ticket status flow（非工单项目替换为核心业务对象状态图）
- Deployment and integration topology

These five project cognition types are root README requirements. Generate each in `zh-CN` and `en`, for 10 required images total.

## Optional Subproject Images

Front, mobile, and server UI images and module maps are optional. Generate them only when the corresponding subproject has a real interface, stable module boundary, or explicit documentation need. Register generated optional images into `asset-manifest.json.extra` and reference them from the owning subproject README. Missing optional images must not block initialization.

Example:

```bash
scripts/register-asset.sh <project> assets/<base>-front/design/zh-CN/front-ui.png \
  assets/prompts/subproject-image-prompt-zh-CN.md \
  --image-type front-ui --locale zh-CN --scope front
```

## Bilingual Asset Contract (HARD RULE)

Generate every required image type in both locales:

- `zh-CN`: Simplified Chinese labels for the default root `README.md` and Chinese subproject README files.
- `en`: English labels for `docs/README_en.md`.

Store the locale as the final directory segment before the filename:

```text
assets/platform/cognition/zh-CN/<slug>-project-hero.png
assets/platform/cognition/en/<slug>-project-hero.png
assets/platform/cognition/zh-CN/<slug>-system-architecture.png
assets/platform/cognition/en/<slug>-system-architecture.png
```

Keep both versions equivalent in image type, information hierarchy, dimensions, and visual style. Do not place English text in the `zh-CN` version except for code identifiers; do not place Chinese text in the `en` version.

## Image Generation Gate (HARD RULE)

1. First load [image-orchestration.md](image-orchestration.md). Create five distinct low-cost `16:9` hero previews and their prompts under `assets/style-previews/`, show them, and wait for user selection. Only an explicit current-request instruction may skip this stage.
2. Previews are never formal assets: do not register them, reference them from production README files, or add them to visual acceptance. `verify-style-previews.py` must output `STATE=style_preview_done` (including the recorded explicit-skip path).
3. After one-time confirmation, write `assets/style-direction.md`. `verify-style-direction.py` must output `STATE=style_direction_done` before a formal image can be registered.
4. Generate final images with Codex-native `imagegen`, once per required image type and locale. Save the full prompt before rendering and make it inherit `style-direction.md`.
5. **每张正式图落盘后立即** 调用 `scripts/register-asset.sh <project> <image-rel-path> <saved-prompt>` 写入 `assets/asset-manifest.json`；提示词文件必须引用 `assets/style-direction.md`。
6. GitHub social preview PNG files are size-gated: `assets/social-preview.png` MUST be smaller than 1 MiB (`1048576` bytes). If the generated file is larger, compress or regenerate it before registration, README handoff, commit, or GitHub upload.
7. Do not use Mermaid, SVG, HTML, screenshots, Graphviz, or local image scripts as substitutes for final visual images unless the user explicitly asks for editable diagrams or code-generated diagrams.
8. 派生项目的图片 sha256 不允许与 `governance/template-image-hashes.json` 中任一条目相同（即"占位图复用"）—— 一旦命中，`verify-assets.sh` 直接 FAIL。
9. required 中文图必须被根 `README.md` 引用，英文图必须被 `docs/README_en.md` 引用，否则 FAIL；未在 manifest 登记却被 README 引用同样 FAIL。
10. optional 图只在真实需要时生成；生成后必须登记到 `extra` 并由对应子项目 README 引用。

## Prompt Assets

Use locale-aware prompt templates under `assets/prompts/`:

- `project-cognition-image-prompt-zh-CN.md`
- `project-cognition-image-prompt-en.md`
- `ui-design-image-prompt.md`

These templates define content and scene responsibilities. They must not hardcode one universal background or blue/green/orange palette; final visual values come from `assets/style-direction.md`.

## README References

After generating images:

1. Save them under `assets/`.
2. Update `assets/README.md`.
3. Update the default Chinese root README with `zh-CN` paths.
4. Update `docs/README_en.md` with `en` paths.
5. Update subproject README files when the images are subproject-specific.
6. Ensure image Markdown is not placed in fenced code blocks.

## Human Visual Acceptance (HARD RULE)

After final README references are in place, review every required image and every generated optional image against `docs/testing/checklist-图片人工验收.md`. Record each result with `scripts/record-visual-acceptance.py`; the record binds reviewer, time, seven checks, and the current image sha256. `scripts/verify-visual-acceptance.py` must output `STATE=visual_acceptance_done` before total validation can pass.

Changing an accepted image invalidates its hash-bound evidence and requires a new review. CI fixtures may use reviewer `ci-fixture` only when `PLATFORM_ALLOW_TEST_ASSET_FIXTURES=1`; that evidence is never valid for a real project delivery.
