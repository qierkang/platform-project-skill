# HTML Prototype Workflow

Use this workflow for wireframes and high-fidelity interactive HTML prototypes. The goal is a reviewable design artifact with realistic behavior, not a production-code shortcut.

## 1. Acquire Design Context

Read only the relevant sources:

1. `docs/product/design/DESIGN.md` and any owning UI specification.
2. Existing tokens, component library, fonts, icons, and representative screens.
3. The actual user flow, roles, permissions, data states, and copy.
4. User-provided screenshots, Figma exports, or reference applications.

Code is stronger evidence than screenshots when both exist. Copy only assets actually used by the prototype and keep them inside its folder. Never treat an example product, person, metric, or brand from an imported design system as a fact about this project.

## 2. Confirm Once

For a new or ambiguous artifact, ask one focused round covering:

- screens or flow in scope;
- wireframe versus high fidelity;
- existing design system or references to bind;
- whether variations should explore visual direction, interaction, layout, or all three;
- 3-5 variations by default when the user is choosing a direction;
- target desktop/mobile viewports and interaction depth.

Do not re-ask palette, type, or brand choices already accepted in `docs/product/design/DESIGN.md` or another current design decision record. If context is missing, state the gap and use clearly labeled assumptions.

## 3. Create the Artifact Folder

Use:

```text
docs/product/design/prototypes/<slug>/
├── index.html
├── prototype.css          # optional when styles are split
├── prototype.js           # optional when behavior is split
├── assets/                # only referenced local assets
├── evidence/              # desktop/mobile screenshots
├── README.md              # scope, assumptions, run instructions
└── prototype-manifest.json
```

Keep small artifacts in one HTML file. Split larger prototypes by coherent responsibility, not arbitrary line count. Close HTML elements explicitly, use double-quoted attributes, and keep user-editable copy in leaf elements.

## 4. Explore Before Converging

When direction is not selected, put 3-5 materially different candidates into one comparison canvas or a clearly labeled in-page variant selector. Keep content and task scope constant so the user compares layout, hierarchy, interaction, and visual language rather than unrelated copy.

Each candidate must have a concise rationale. Vary meaningful dimensions such as navigation model, density, focal hierarchy, component composition, interaction flow, and typography. A recolor alone is not a distinct candidate.

Wait for the user's choice before expanding a candidate into a full multi-screen prototype. Record rejected candidates; do not silently overwrite them.

## 5. Build Realistic Interaction

The chosen prototype must include the states required by its flow:

- hover, focus-visible, pressed, selected, and disabled;
- loading, empty, error, success, permission, and stale-data where applicable;
- form validation near the relevant field;
- multi-step navigation and back/escape behavior;
- modal, drawer, menu, and focus restoration behavior;
- touch targets of at least 44px on mobile;
- reduced-motion handling when animation exists;
- long labels, dense data, and narrow viewport behavior.

Use one owner for shared state. Prefer semantic HTML, CSS custom properties, and progressive enhancement. Use inline styles only for genuinely dynamic values. Avoid generic dashboard cards, decorative gradients, excessive pills, and motion that does not explain state or hierarchy.

## 6. Runtime Choice

Use this order:

1. Existing project runtime and components when the user wants a close design-system match and the prototype can remain isolated.
2. Self-contained HTML/CSS/JavaScript for portable prototypes.
3. Pinned external React/Babel CDN only after explicit approval; document that the prototype requires network access.

Never add prototype-only dependencies to the production application package manifest without a separate implementation request.

## 7. Handoff Boundary

After approval, summarize selected behavior, tokens, components, responsive rules, states, and unresolved questions in the prototype README. Production implementation must be performed separately through `frontend-development` and the appropriate implementation Profile. Do not copy prototype code blindly into production.
