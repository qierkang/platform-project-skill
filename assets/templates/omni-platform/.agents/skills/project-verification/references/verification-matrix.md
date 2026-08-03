# Verification Matrix

| Changed surface | Minimum evidence |
|---|---|
| Frontend or mobile TypeScript | affected package build; browser check for visual or interaction behavior |
| Server TypeScript | server build; affected HTTP behavior when runnable |
| Shared workspace configuration | root build and affected package commands |
| Docker or environment mapping | `docker compose config -q` and standalone profile config |
| README or local assets | referenced paths exist and Markdown renders directly |
| Agent rules or project Skills | project Skill verifier passes; trigger descriptions match scope |
| Bug fix | reproduction fails before or is otherwise evidenced, then passes after the fix |

Use the narrowest command that proves the changed behavior, then expand only when the blast radius requires it.
