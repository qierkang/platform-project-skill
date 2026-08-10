# Image Orchestration

Use this file whenever a workflow will create raster images. Baoyu Skills provide scene planning, layout, style, prompt, and confirmation patterns; they are not copied into the generated project. Final bitmaps use the current Codex-native `imagegen` backend through the `baoyu-image-gen` execution contract.

## Scene Router

| Scene | Planning capability | Required behavior |
|---|---|---|
| Project hero, README Hero, social preview, product cover, brand key visual | `baoyu-cover-image` | Choose type, palette, rendering, text level, mood, font, and composition. Use an exact project title and a strong focal anchor. |
| Architecture, business flow, status flow, deployment topology, comparisons, data/module relationships | `baoyu-infographic` | Analyze the real information structure first, then choose layout independently from style. Preserve facts and arrow directions. |
| Multi-page knowledge cards, project introduction series, social decomposition, tutorial cards | `baoyu-xhs-images` | Optional only. Plan a card outline, generate every prompt before rendering, and use the first image as a consistency anchor when references are supported. |
| User story, usage scenario, onboarding story, problem-to-solution narrative | `baoyu-comic` | Optional and narrative-only. Require a genuine story arc; never turn an ordinary architecture diagram into a comic. |
| Saved-prompt rendering, references, aspect/quality/model control, batch execution | `baoyu-image-gen` | Use Codex-native `imagegen`; preview with `normal` / `1K`, final images with the chosen production quality. Save every prompt before rendering. |

The router selects planning rules, not another raster backend. Do not copy Baoyu source files or require Baoyu runtime preferences inside a derived project.

## Phase 1: Project Facts

Before image generation, inspect only the relevant project entrypoints, README, package/service boundaries, deployment files, and existing brand references. Write `assets/style-previews/project-overview-brief.md` with the exact title, users, value, applications/modules, real relationships, approved labels, locale, and prohibited inventions. Strip secrets and private infrastructure details.

The same brief and information density must drive all five previews. Record its sha256 in each preview prompt so a color-only or content-changing comparison cannot pass the gate.

## Phase 2: Five Low-Cost Style Previews

Unless the current user request explicitly says “skip previews”, “generate directly in style X”, or equivalent:

1. Create exactly five prompts under `assets/style-previews/prompts/` for the same project overview / hero image.
2. Keep title, facts, aspect (`16:9`), text level, and information density identical.
3. Change the style family, palette, rendering method, and composition. Use five distinct style families, at least four rendering families, and at least four composition families. A palette swap alone is invalid.
4. Render five PNG candidates at `normal` / `1K` and save them under `assets/style-previews/`.
5. Adapt the candidate families to the project domain. A useful starting set is Swiss editorial, warm flat vector, hand-drawn infographic, screen print / retro poster, and soft 3D; do not hardcode this set when other directions fit better.
6. At most one candidate may use dark navy/cyan neon. Without existing brand evidence or a user request, dark neon must not be the default or first recommendation.
7. Record each result with `scripts/record-style-preview.py`, then run `scripts/verify-style-previews.py` and require `STATE=style_preview_done`.
8. Measure every render with ISO-8601 start/end timestamps and elapsed seconds. Record whether generation was sequential, parallel, or backend batch; report per-image duration, average generation duration, summed generation time, and total wall-clock time.
9. Because the five renders are independent, prefer parallel or backend-batch generation when the active backend supports it. Save each output separately, then serialize manifest recording so concurrent writes cannot lose results.

Preview files are exploratory evidence, not formal assets:

- never add them to `asset-manifest.json`;
- never reference them from the production README;
- never add them to `visual-acceptance.json`;
- never use them to satisfy a required or optional image path.

Display all five images together with number, style family, palette, rendering, composition, and timing. Explicitly call them low-resolution candidates, print the total wall-clock time, and stop. Do not create `assets/style-direction.md` or generate formal bilingual images before the user selects a direction.

## Explicit Preview Skip

A current-request opt-out may bypass rendering the five candidates, but it does not bypass visual-direction capture. Write `assets/style-direction.md` with:

- `preview_mode: skipped`;
- `selected_preview: direct`;
- `confirmed_by: user`;
- the user's exact authorization in `skip_authorization_quote`;
- every other field required below.

The skip is request-scoped. A default, old preference, or inferred urgency is not authorization.

## Phase 3: One-Time Confirmation

After showing the previews, collect all remaining choices in one confirmation round:

- selected candidate number;
- primary palette and requested color adjustments;
- rendering;
- mood: `subtle`, `balanced`, or `bold`;
- typography direction;
- text level: `none`, `title-only`, or `title-and-labels`;
- Chinese/English scope;
- reference-image use;
- required and optional scope;
- whether scenes may make small layout changes inside the shared visual language.

Do not repeatedly ask questions whose answers are already established by project facts or the selected preview.

## Phase 4: Style Direction Record

Copy `assets/style-direction.template.md` to `assets/style-direction.md` and replace every placeholder. Required frontmatter:

```yaml
---
selected_preview: "1" # 1..5, or direct when explicitly skipped
preview_mode: selected # selected | skipped
confirmed_by: user
confirmed_at: 2026-01-01T00:00:00Z
palette: "named colors and useful hex values"
rendering: "rendering family and material treatment"
mood: balanced
typography: "font direction"
text_level: title-and-labels
locales: "zh-CN,en"
reference_images: none
required_scope: "five root cognition types in zh-CN and en"
optional_scope: none
allow_scene_layout_variation: true
prohibited_styles: "dark navy neon default, sci-fi HUD, invented metrics"
skip_authorization_quote: "" # required only when preview_mode=skipped
---
```

The body must contain `Project Facts`, `Composition`, `Scene Routing`, `Preview Prompt Paths`, and `Final Image Rules`. Record Cover/Infographic/XHS/Comic routing and all five preview prompt paths. Run `scripts/verify-style-direction.py`; require `STATE=style_direction_done` before any formal asset is registered.

## Phase 5: Formal Images

Every final prompt must cite and inherit `assets/style-direction.md`:

- project hero / social preview: Cover planning, with the selected palette, rendering, typography, mood, text level, and focal composition;
- architecture / flow / topology: Infographic planning, selecting a layout that matches the verified relationship (`structural-breakdown`, `linear-progression`, `circular-flow`, `isometric-map`, `comparison-matrix`, and so on) while preserving the selected style;
- optional card series: XHS planning, with an outline and card prompts saved before rendering;
- optional narrative image: Comic planning only when a real story arc exists;
- all rendering: saved prompt → Codex-native `imagegen`.

Equivalent `zh-CN` and `en` images must keep facts, hierarchy, layout, and visual style aligned. Labels may differ only by faithful translation and necessary text fitting. Never invent modules, metrics, users, states, integrations, or deployment relationships.

After rendering, continue the existing formal gates: `register-asset.sh`, README references, sha256 validation, template-hash rejection, human visual acceptance, and total validation.
