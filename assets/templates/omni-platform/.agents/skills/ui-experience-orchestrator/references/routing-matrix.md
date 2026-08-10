# UI Profile Routing Matrix

| Facts | Primary Profile | Additional Profile |
|---|---|---|
| artifact=prototype, wireframe, or design-system | ui-prototype-html | none; Baoyu Design owns the isolated HTML artifact workflow |
| artifact=implementation plus admin or data plus React | ui-enterprise-react | motion by level; polish only in review |
| artifact=implementation plus brand | ui-visual-premium | motion by level; polish only in review |
| artifact=implementation plus mobile | ui-mobile-premium | motion only when touch behavior remains primary |
| artifact=implementation plus standard | baseline frontend-development | motion by level; polish only in review |
| none or micro motion | no GSAP Profile | CSS and native behavior first |
| rich motion | current primary | motion-gsap |
| advanced motion | current primary | motion-gsap-advanced |
| review phase | current primary | ui-polish |

Only one implementation Profile or the isolated `ui-prototype-html` Profile may be selected. Prototype work must not silently change the production component system, dependencies, or design source of truth.
