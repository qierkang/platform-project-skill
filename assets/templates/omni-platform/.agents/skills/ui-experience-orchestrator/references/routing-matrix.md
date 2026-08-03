# UI Profile Routing Matrix

| Facts | Primary Profile | Additional Profile |
|---|---|---|
| admin or data plus React | ui-enterprise-react | motion by level; polish only in review |
| brand | ui-visual-premium | motion by level; polish only in review |
| mobile | ui-mobile-premium | motion only when touch behavior remains primary |
| standard | baseline frontend-development | motion by level; polish only in review |
| none or micro motion | no GSAP Profile | CSS and native behavior first |
| rich motion | current primary | motion-gsap |
| advanced motion | current primary | motion-gsap-advanced |
| review phase | current primary | ui-polish |

Only one primary UI Profile may be selected. Composable Profiles must not silently change the primary component system or design source of truth.
