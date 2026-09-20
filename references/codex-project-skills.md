# Codex Project Skills

Use this rule when initializing a new platform project or changing the bundled project Skill baseline or UI Profiles.

## Architecture

Generated projects use four layers:

1. AGENTS.md is the always-on project contract and routing entry.
2. .agents/skills/name/SKILL.md is the task workflow source of truth.
3. .agents/skills/manifest.json schema v3 identifies `platform-project-skill`, declares eight baseline Skills plus deterministic UI Profiles, and enforces project-local-only automatic routing.
4. .agents/vendor-skills.lock.json records reviewed upstream provenance, fixed commits, licenses, and local safety adaptations.

Each Skill also contains agents/openai.yaml for Codex presentation metadata. Package AGENTS files add local rules but do not duplicate full workflows.

Do not create copied .codex/skills or .claude/skills trees. If another agent needs an adapter, use per-Skill links and validate them.

Generated projects are self-contained across computers. Automatic routing must not load or fall back to `~/.agents/skills/`; a missing project Skill is a validation failure. A global Skill may be used only when the current user explicitly names it and the response identifies its global source. See `references/skill-scope-routing.md`.

## Baseline Skills

| Skill | Responsibility |
|---|---|
| karpathy-guidelines | Scope control, assumptions, dirty-worktree safety, focused verification |
| frontend-development | React and TypeScript implementation |
| frontend-code-review | Findings-first frontend review |
| backend-development | API implementation boundaries |
| backend-code-review | Backend correctness, security, contract, and data integrity |
| project-verification | Build, Docker, HTTP, browser, and evidence selection |
| handoff-project-safe | Repository-local task compression under docs/delivery/handoffs |
| ui-experience-orchestrator | Deterministic UI, data, motion, and polish routing |

## UI Profiles

The manifest selects either the isolated HTML prototype Profile or one production primary UI Profile plus compatible motion and polish Profiles. Use references/ui-experience-profiles.md for the routing contract.

Optional project Skills are bundled and validated but are not baseline defaults:

- ant-design-experience
- taste-visual-direction
- ui-ux-pro-max-design-system
- data-product-ux
- gsap-motion
- gsap-motion-advanced
- impeccable-ui-polish
- baoyu-design-prototyping

No Profile may install a global MCP, provider hook, proxy, background service, or user configuration. Ant Design and GSAP dependencies remain opt-in until real implementation requires them.

`taste-visual-direction` is not a copied upstream bundle. It keeps the project design contract authoritative and selectively applies brief inference, Greenfield/Preserve/Overhaul classification, three reasoned dials, anti-template checks, and pre-flight review. It must not import upstream stack defaults, fabricate realistic content, force image-to-code, or bypass Baoyu prototype and formal-image routes.

## Skill Quality Rules

- Every direct child of .agents/skills contains SKILL.md with YAML frontmatter and agents/openai.yaml.
- Skill name equals the directory name and is unique.
- Description states capability plus precise trigger conditions.
- Detailed checklists live under the owning Skill references directory.
- Paths are repository-relative; machine-specific absolute paths are forbidden.
- Review Skills distinguish defects from preferences.
- Verification distinguishes source inspection, build, runtime health, and workflow proof.
- Every discovered Skill is declared by baseline or a Profile.
- Manifest schema v3 declares `generator.name=platform-project-skill`, `automatic_scope=project-local-only`, `allow_global_fallback=false`, and `allow_explicit_global=true`.
- Verification succeeds with an empty temporary `HOME`, proving that the project does not depend on global ECC Skills.
- Vendor sources use a 40-character commit SHA and recorded license.
- Material vendor references declared in `local_reference_checksums` must stay inside their owning Skill and match their recorded sha256.
- Headroom, system-temp handoffs, upstream installers, and provider hooks are excluded.

## Required Verification

Run from a generated project root:

    pnpm verify:agents
    pnpm verify:agents:baseline
    pnpm verify:agents:profiles
    pnpm profiles:list
    pnpm verify:frontend-experience:contract
    bash <platform-project-skill>/scripts/score-skill-routing.sh <generated-project>

Select a concrete UI route with:

    bash scripts/util-select-agent-profiles.sh --surface data --stack react --motion micro --phase plan --artifact implementation

Select an isolated HTML prototype route with:

    bash scripts/util-select-agent-profiles.sh --surface data --stack react --motion micro --phase plan --artifact prototype

After real UI implementation and browser evidence:

    pnpm verify:frontend-experience

Agent readiness does not mean a page passed UX acceptance. Initialization validates the frontend experience contract only; full frontend_experience_done requires real implementation evidence.

Existing projects remain non-invasive: the platform Skill may use its bundled Baoyu Design adaptation to create an isolated prototype under the target's `docs/product/design/prototypes/`, but it must not install or replace target project Skills unless the user explicitly requests Codex Skill enablement.
