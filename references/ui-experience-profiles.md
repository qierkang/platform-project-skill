# UI Experience Profiles

Use this rule when maintaining the bundled UI Profile architecture or when a generated project starts frontend design, implementation, motion, or polish work.

## Purpose

Profiles provide deterministic routing. They do not install dependencies, hooks, MCP servers, proxies, or global configuration. All bundled external capabilities are reviewed project-local adaptations with provenance pinned in .agents/vendor-skills.lock.json.

## Required Facts

Before UI work, determine five facts:

| Fact | Allowed values |
|---|---|
| surface | admin, data, brand, standard, mobile |
| stack | react, other |
| motion | none, micro, rich, advanced |
| phase | plan, build, review |
| artifact | implementation, prototype, wireframe, design-system |

Run the generated project selector with all five facts. `artifact` defaults to `implementation` for backward compatibility, but agents must pass it explicitly when the requested deliverable is an HTML design artifact. Do not combine the isolated prototype Profile with implementation, motion, or polish Profiles.

## Routing

| Condition | Profile |
|---|---|
| HTML prototype, wireframe, or design-system preview | ui-prototype-html only |
| admin or data plus React | ui-enterprise-react |
| admin or data plus another framework | ui-data-framework-neutral |
| brand or showcase | ui-visual-premium |
| mobile or H5 | ui-mobile-premium |
| standard | baseline frontend-development (no primary UI Profile) |
| any production implementation (`artifact=implementation`) | add ui-interaction-components |
| rich motion | add motion-gsap |
| advanced motion | add motion-gsap-advanced |
| review phase | add ui-polish |

None and micro motion use CSS or native behavior first. UI polish is never an initial design source.

## 菜单与指定页面动效

设计单选导航、标签切换或指定页面的渐进构建时，读取项目内 `.agents/skills/ui-experience-orchestrator/references/motion-patterns.md`（[母版原文](../assets/templates/omni-platform/.agents/skills/ui-experience-orchestrator/references/motion-patterns.md)）。单选切换优先用 Sliding Active Indicator；AI Blueprint Reveal 按页面指定，Agent Build 是可选的多鼠标协作表现，不是实际代理。将适用页面、触发和跳过条件写入项目设计规范。不要因初始化或补齐指南而自动改写已有 UI。

`ui-prototype-html` uses the reviewed Baoyu Design adaptation and writes only to `docs/架构与设计/原型/`. It may inspect the real project design system, but it must not change production source, dependencies, or build tools. Once the user approves a prototype, switch to `artifact=implementation` for real application work.

`ui-interaction-components` is always added for `artifact=implementation` and never for the isolated prototype route. It selects the `frontend-interaction-components` Skill: reuse the existing design system or native controls first, then opt in only to the listed component library the task actually needs (toast, command menu, OTP, animated number, carousel, drag sort, calendar, upload, table, anchored floating layer). It is guidance only and must not install dependencies, scaffold package changes, or alter the existing component system by itself.

## Quality Boundary

A Profile selection is guidance, not acceptance evidence. UI delivery requires an observed build plus the generated project frontend experience record and verifier. Initialization validates only that this contract exists; it does not claim an unfinished page passed UX acceptance.

## Vendor Boundary

- Ant Design is an opt-in React dependency, not a Skill package.
- Taste is a stage-specific visual-direction adaptation: stable v1 dials plus reviewed v2 brief, Preserve/Overhaul, anti-template, and pre-flight concepts. It does not install upstream dependencies, own raster assets, or apply to admin/data and isolated prototype routes.
- UI UX Pro Max is a stage-specific design-system adaptation.
- GSAP is split into rich and advanced motion Profiles.
- Impeccable is review-only and includes no provider hooks.
- Handoff writes only to docs/方案与交接/交接记录.
- Baoyu Design is prototype/HTML-only, has no installer or external publishing integration, and cannot substitute HTML screenshots for formal raster assets.
- Headroom is intentionally excluded.
