# Design-System Binding

Use this reference when the deliverable is a design-system definition, component exploration, or review page.

## Precedence

Apply visual authority in this order:

1. Explicit current user requirements and accessibility needs.
2. Existing product brand, tokens, components, and `docs/product/design/DESIGN.md`.
3. An explicitly selected imported design system.
4. The selected project UI Profile.
5. Baoyu Design exploration suggestions.

Upstream examples are visual references only. Never import their product facts, people, brands, metrics, or copy.

## Required Coverage

The design-system preview must expose:

- semantic color roles and light/dark behavior when supported;
- type scale, spacing rhythm, radii, borders, elevation, and density;
- layout grid and responsive breakpoints;
- buttons, links, inputs, selection controls, navigation, overlays, feedback, and data-display components relevant to the product;
- hover, focus, active, selected, disabled, loading, empty, error, destructive, permission, and stale-data states;
- keyboard behavior, focus order, contrast, reduced motion, and touch targets;
- at least one dense desktop composition and one narrow mobile composition.

Keep raw values separate from semantic roles. Every new rule must trace to a recurring product need. Do not create a second token source: update `docs/product/design/DESIGN.md` after user approval, while the HTML remains the review surface.

## Comparison and Approval

When the system direction is unresolved, show 3-5 coherent directions in one HTML comparison surface. Keep component coverage identical between candidates. After the user selects one, record the decision and unresolved exceptions in `prototype-manifest.json`; only then update the authoritative design contract.

Do not mark a system approved based on automated checks alone. Do not modify production components until a separate implementation request is active.
