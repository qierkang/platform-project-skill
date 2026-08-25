# Project-local Skill Scope Routing

Use this contract when generating or validating a new platform project.

## Portability Goal

A generated repository must carry every Skill required for its automatic workflows. Moving the repository to another computer must not require global ECC Skills, a user-specific Skill directory, or a machine-specific symlink.

## Manifest Contract

`.agents/skills/manifest.json` must use schema v3 and declare:

```json
{
  "generator": {
    "name": "platform-project-skill",
    "version": "<semantic-version>"
  },
  "skill_routing": {
    "automatic_scope": "project-local-only",
    "allow_global_fallback": false,
    "allow_explicit_global": true
  }
}
```

- `project-local-only` means automatic task routing can select only Skills declared by the project manifest.
- The creation script stamps `generator.version` from the source `platform-project-skill/SKILL.md`; derived regression rejects version drift.
- A missing project Skill is an integrity failure. Never hide it by loading a similarly named global Skill.
- `allow_explicit_global` applies only when the current user explicitly names a global Skill. The response must identify that global source.
- Project Skill directories must be real repository content, not links to `~/.agents/skills/` or another machine path.

## Compatibility

Generated schema-v2 projects remain valid in their existing repositories. Global routing may recognize the complete historical eight-Skill baseline as a legacy platform project, but new generation and current validation use schema v3. Existing projects are upgraded only through an explicit maintenance request; do not rewrite their manifest during unrelated work.

## Required Evidence

The generated project verifier must emit:

```text
SKILL_SCOPE=project-local-only
GLOBAL_FALLBACK=disabled
EXPLICIT_GLOBAL=allowed
STATE=agent_ready_done
```

The derived regression must also run the verifier with an empty temporary `HOME` and prove that enabling global fallback fails validation.
