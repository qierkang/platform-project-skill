# UI Profile Routing Matrix

| Facts | Primary Profile | Additional Profile |
|---|---|---|
| artifact=prototype, wireframe, or design-system | ui-prototype-html | none; Baoyu Design owns the isolated HTML artifact workflow |
| artifact=implementation plus admin or data plus React | ui-enterprise-react | ui-interaction-components; motion by level; polish only in review |
| artifact=implementation plus brand | ui-visual-premium | ui-interaction-components; motion by level; polish only in review |
| artifact=implementation plus mobile | ui-mobile-premium | ui-interaction-components; motion only when touch behavior remains primary |
| artifact=implementation plus standard | baseline frontend-development | ui-interaction-components; motion by level; polish only in review |
| none or micro motion | no GSAP Profile | CSS and native behavior first |
| rich motion | current primary | motion-gsap |
| advanced motion | current primary | motion-gsap-advanced |
| review phase | current primary | ui-polish |

Only one primary implementation Profile or the isolated `ui-prototype-html` Profile may be selected. `ui-interaction-components` is an additional implementation-only Profile for component-library guidance; it never appears in the prototype route. Prototype work must not silently change the production component system, dependencies, or design source of truth.
