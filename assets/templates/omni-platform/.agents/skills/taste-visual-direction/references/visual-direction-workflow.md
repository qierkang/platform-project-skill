# Visual Direction Workflow

Use this workflow only after `ui-experience-orchestrator` selects `ui-visual-premium` or `ui-mobile-premium` for a production implementation. It plans brand, showcase, marketing, premium web, and touch-first H5 direction. It does not own admin/data surfaces, HTML prototypes, native mobile UI, formal raster assets, or implementation acceptance.

## 1. Read Project Facts

Read the user brief, `AGENTS.md`, `docs/product/design/DESIGN.md`, existing tokens and components, real page content, reference images or URLs, audience, accessibility needs, and regulated or trust-sensitive constraints. Existing evidence outranks aesthetic preference.

Before choosing a style, write one short Design Read:

> Reading this as: `<surface>` for `<audience>`, with a `<tone>` language, constrained by `<existing system or product facts>`.

Ask one focused question only when two plausible readings would materially change the result. Otherwise state the safe assumption and continue. Never fall back to a generic dark-tech, centered-hero, gradient, or card-grid treatment just because the brief is incomplete.

## 2. Classify Change Mode

- **Greenfield**: no established visual system exists.
- **Redesign - Preserve**: modernize the presentation while retaining brand, information architecture, content, and behavior. This is the default for existing projects.
- **Redesign - Overhaul**: replace the visual language while retaining verified content and product behavior. This requires explicit user approval.

For Preserve or Overhaul, audit before editing:

- brand tokens, typography, logo treatment, radius, elevation, and imagery;
- routes, navigation, page hierarchy, conversion paths, forms, and analytics identifiers;
- signature patterns worth keeping and defects supported by browser or code evidence;
- accessibility, SEO metadata, responsive behavior, and loading, empty, error, success, disabled, permission, and stale states.

Do not silently change route slugs, anchor IDs, navigation labels, form names or order, analytics hooks, the brand wordmark, legal or consent copy, business terminology, or verified content.

## 3. Set the Three Dials

Record values from 1 to 10 with one-line reasons:

- `DESIGN_VARIANCE`: predictable symmetry to expressive composition.
- `MOTION_INTENSITY`: static feedback to coordinated storytelling.
- `VISUAL_DENSITY`: spacious focus to information-rich presentation.

Derive values from the audience and task instead of using a universal preset. Trust-sensitive and accessibility-critical work normally lowers variance and motion. Preserve mode starts from the existing system. A high motion value is not permission to animate without purpose; `ui-experience-orchestrator` still controls the motion Profile.

## 4. Bind to the Existing Foundation

Reuse the project's framework, component system, tokens, fonts, and dependencies. When an official design system already exists, extend it rather than approximating or mixing another system into the tree. A new package is a separate dependency decision and must not be installed by this Skill.

Update `docs/product/design/DESIGN.md` with:

- Design Read, change mode, verified facts, and preserved elements;
- the three dials and their reasons;
- palette roles, typography scale, spacing rhythm, grid, radius, elevation, imagery, and focal hierarchy;
- interaction tone, motion purpose, reduced-motion behavior, and state treatment;
- responsive composition rules, prohibited patterns, and implementation boundaries.

The contract should describe roles and relationships, not freeze every page into one layout.

## 5. Reject Template-Looking Output

Unless the brief explicitly justifies them, reject:

- dark navy/cyan neon or purple gradients as the automatic technology aesthetic;
- a centered hero followed by three equal feature cards;
- interchangeable white cards for every content type;
- decorative glass, glow, dots, pills, section numbers, version stamps, status strips, or scroll cues;
- repeated section compositions with no content-driven variation;
- inconsistent accent colors, corner-radius systems, lighting, icon families, or theme changes;
- fake product screenshots built from decorative rectangles;
- invented logos, testimonials, metrics, customer names, features, integrations, screenshots, or attribution.

Do not invent "realistic" data to make a screen feel complete. Use verified content, clearly labeled fixtures, or explicit empty states. Locale punctuation and copy rules follow the project's language contract; upstream English-specific punctuation bans are not global project rules.

## 6. Keep Artifact Boundaries Clear

- HTML concepts and variant selection belong to `baoyu-design-prototyping` under `docs/product/design/prototypes/`.
- Production code belongs to the selected frontend implementation Profile.
- Rich or advanced motion belongs to the matching GSAP Profile only when selected.
- Formal images follow the project image-orchestration and Codex-native `imagegen` gates.
- Taste direction may inform a UI reference, but it cannot replace `assets/style-direction.md`, asset registration, or visual acceptance.

## 7. Pre-Flight

Before implementation handoff or redesign completion, confirm:

- the Design Read, mode, dials, and design source of truth are recorded;
- existing stack, brand, routes, fields, analytics, legal copy, and product behavior are preserved within scope;
- every visible claim and relationship comes from project facts;
- layout families vary for a content reason rather than random novelty;
- palette, type, spacing, radius, elevation, imagery, and icons form one coherent system;
- desktop, narrow, touch, long-label, localization, overflow, and zoom cases remain usable;
- loading, empty, error, success, disabled, permission, and stale states are addressed where applicable;
- focus, keyboard, contrast, reduced motion, and semantic structure remain accessible;
- every animation has a user-experience purpose and remains interruptible where interaction requires it;
- no dependency, framework, or component-system change occurred without explicit approval;
- the affected build and browser workflow are run before claiming implementation acceptance.

If a check fails, record the gap as an implementation or review task. A written direction is planning evidence, not proof that a page has passed UX acceptance.
