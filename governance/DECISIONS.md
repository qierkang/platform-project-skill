# Decisions

## DEC-0001: Single Skill for New and Existing Projects

Use one skill instead of splitting new project initialization and existing project upgrades.

Reason:

- The same README, assets, graphify, AGENTS, and CLAUDE rules apply to both paths.
- Split skills would drift and increase maintenance cost.

## DEC-0002: Keep omni-platform as Bundled Template

Store the current mother template under `assets/templates/omni-platform/`.

Reason:

- New project creation should copy a known-good baseline instead of reconstructing from memory.
- Template sync can be handled explicitly with `scripts/sync-omni-template.sh`.

## DEC-0003: Non-Invasive Existing Project Upgrade

Default old project upgrades must not change source structure, business naming, build tools, or technology stack.

Reason:

- Existing projects often carry historical constraints.
- The skill's goal is AI handoff enablement, not business refactoring.

## DEC-0004: Separate Public Fork Productization From Conservative Existing Upgrade

Use a dedicated `open-source-fork` route when a public repository is copied into a
new project name and then rebranded, productized, or prepared as a public-facing
project.

Reason:

- Conservative existing upgrades preserve README content and prefer append-only changes.
- Public fork/productization work treats the Chinese README, social preview, visual assets, and
  attribution as part of the product surface.
- A separate route prevents agents from passing baseline checks while missing the
  open-source README mother-template contract.

## DEC-0005: Prefer Shared Infrastructure Before Standalone Containers

Generated platform projects must reuse shared PostgreSQL / Redis first. The bundled
template keeps standalone PostgreSQL / Redis only behind the `standalone-infra`
Compose profile.

Reason:

- The user's local and server environments already maintain shared database/cache
  containers.
- Creating one database container per project scatters data, increases operational
  cleanup cost, and makes migration harder.
- A fallback profile still keeps projects runnable on clean machines where shared
  infrastructure does not exist.

## DEC-0006: Codex Uses Project-Local `.agents/skills` As The Skill Source Of Truth

New platform projects include a small technology-aligned Skill baseline under
`.agents/skills/`. `AGENTS.md` keeps always-on repository rules and routes tasks to
Skills; it does not duplicate full Skill workflows.

Reason:

- Codex can discover project workflows without depending on user-level Skills.
- Precise descriptions allow on-demand loading instead of injecting every checklist.
- `agents/openai.yaml` provides Codex-facing presentation metadata without changing
  the portable `SKILL.md` contract.
- The baseline contains only verified platform-stack knowledge. Business-domain
  Skills are added later, after real workflows stabilize.
- Existing projects remain opt-in so the non-invasive upgrade contract is preserved.

## DEC-0007: Codebase Memory Is Explicit And Project-Local

Initialization may create a safe wrapper and ignore rules, but it must not download a
binary, register a global MCP server, enable automatic indexing/watchers, or scan the
whole workspace. Indexing requires explicit approval and a project-internal subproject.

Reason:

- Global background indexing couples unrelated projects and can exhaust host resources.
- A project-local cache, bounded workers, and path checks make scope and cleanup auditable.

## DEC-0008: Total Validation Owns `validation_done`

`check-project-baseline.sh` owns only `baseline_done/failed`.
`validate-platform-project.sh` is the only script that may emit
`validation_done/failed` after Agent, asset, structure, README, and Compose checks.

Reason:

- A structural check cannot prove assets, project Skills, or deployment configuration.
- A single terminal state prevents agents from reporting completion after a partial gate.

## DEC-0009: Graphify Is Explicit, Never An Edit Hook

The template does not install an Edit/Write hook for graphify. Agents may refresh the
graph only when architecture analysis, code-map refresh, or a lifecycle checkpoint needs it.

Reason:

- Full rebuilds after ordinary edits are expensive and hard to observe.
- Silent hook failures create false confidence and make CI behavior differ from local work.

## DEC-0010: Visual Acceptance Evidence Is Hash-Bound

Machine asset validation is necessary but not sufficient. Every required image and every
generated optional image must have a human acceptance record bound to the current file
sha256, reviewer, review time, and seven explicit checks.

Reason:

- File existence and manifest integrity cannot detect invented modules, incorrect arrows,
  unreadable labels, translation drift, or sensitive information.
- Hash binding automatically invalidates an approval when the image changes.
- CI fixture reviewers remain isolated behind an explicit test-only environment flag.

## DEC-0011: README Gates Are Locale-Aware

Chinese project READMEs use the `zh-project` profile. The English project entry uses an
independent `en-project` profile with equivalent required information categories.

Reason:

- Reusing Chinese heading tokens for English documents creates false failures.
- Skipping English validation allows condensed or stale translations to pass release gates.

## DEC-0012: External UI Capabilities Are Pinned Local Adaptations

Generated projects bundle reviewed project-local adaptations for Ant Design, GSAP Skills, Taste Skill, UI UX Pro Max, Impeccable, and Handoff. The vendor lock records upstream commit, license, selected scope, and local changes.

Reason:

- Copying upstream installers and hooks would violate the no-global-side-effect boundary.
- Fixed provenance makes drift and license review auditable.
- Stage-specific local Skill names prevent several broad UI Skills from competing for the same task.
- Ant Design is a React dependency and remains opt-in rather than masquerading as an always-on Skill.

## DEC-0013: UI Routing Is Deterministic And Evidence-Gated

UI work must classify surface, stack, motion, phase, and artifact. Prototype, wireframe, and design-system artifacts use the isolated HTML Profile; production implementation uses at most one primary UI Profile, with motion and post-build polish composable. Initialization validates the contract only. A real page reaches frontend_experience_done only with observed build, desktop/mobile evidence, state coverage, accessibility, responsiveness, and motion checks.

Reason:

- “Choose dynamically” is unreliable unless allowed values and conflict rules are machine-checked.
- More animation is not equivalent to better UX.
- Data-heavy products need explicit semantics, state, scale, and recovery rules beyond visual styling.
- A scaffold cannot truthfully claim that an unfinished page passed UX acceptance.

## DEC-0014: Baoyu Design Is An Isolated HTML Artifact Workflow

The pinned Baoyu Design adaptation is used only for high-fidelity HTML prototypes, wireframes, interaction exploration, and design-system previews. It writes to `docs/架构与设计/原型/`, binds to the project's existing design contract, and hands approved behavior back to the normal production implementation workflow.

Reason:

- HTML prototypes need deeper interaction and browser verification than raster mockups provide.
- Treating a prototype generator as a production framework would conflict with existing source stacks and non-invasive upgrades.
- Separating `artifact` routing prevents Baoyu Design, implementation Profiles, GSAP, polish, and the raster image pipeline from competing for the same task.
- External providers, publishing integrations, installers, and automatic updates are unnecessary for the required prototype scope and remain disabled.

## DEC-0015: Image Planning Is Routed Before Native Raster Generation

`platform-project-skill` uses Baoyu Cover, Infographic, XHS Images, Comic, and Image Gen as planning patterns through a project-local orchestration contract. It does not copy their implementations. Codex-native `imagegen` remains the raster backend.

Before formal assets, the project produces five low-cost previews for identical facts, waits for user selection (or records an explicit current-request skip), and writes `assets/style-direction.md`.

Reason:

- Technical subject matter otherwise collapses toward repetitive dark navy/cyan imagery.
- Separating scene planning from rendering preserves specialized information architecture without adding provider hooks or copied Skill code.
- Prompt, selection, and state evidence make visual direction reproducible and prevent previews from masquerading as formal assets.

## DEC-0016: Generated Projects Default To Chinese-Only README Assets

New and productized platform projects generate one Simplified Chinese README and five `zh-CN` cognition images. English README files, English prompts, and English image variants are not part of the default scaffold or validation contract.

Reason:

- A second locale doubles formal image rendering and visual-acceptance work without improving the user's current delivery path.
- Chinese-only output keeps the style-preview and formal-asset gates while reducing generation time and maintenance drift.
- Existing translated documents are preserved during non-invasive upgrades; the change controls new generation rather than deleting user content.

## DEC-0017: Taste Is A Selective Visual-Direction Adaptation

Generated projects keep one project-local `taste-visual-direction` Skill. It combines the stable v1 three-dial model with reviewed v2 brief inference, redesign-mode, anti-template, and pre-flight concepts. The project design contract, existing stack, verified content, deterministic UI Profiles, Baoyu prototype route, and native raster workflow remain authoritative.

Reason:

- The previous six-step adaptation established direction but did not provide an audit-first redesign mode or a concrete pre-flight.
- The upstream experimental v2 also contains framework, dependency, English-copy, image-to-code, and stylistic defaults that are unsafe as platform-wide rules.
- Selective adaptation captures the useful design reasoning without installing upstream code or allowing a broad design Skill to compete with product, motion, prototype, and image owners.

## DEC-0018: Generated Projects Use Project-local-only Skill Routing

New platform projects use manifest schema v3 to record `platform-project-skill` as the generator and restrict automatic Skill routing to repository-local Skills. Automatic global fallback is disabled; a global Skill remains available only when the current user explicitly names it.

Reason:

- A generated project must behave consistently after being cloned or copied to a computer without ECC global Skills.
- Global fallback can hide an incomplete project scaffold and produce different workflows on different machines.
- Explicit provenance and routing fields are more stable than inferring project type from a changing list of baseline Skill names.
- Existing schema-v2 projects remain untouched until an explicit upgrade, preserving the non-invasive boundary.

## 2026-09-28 — 0.9.0 本地升级安全与能力去重

- 采用先计划、显式应用、逐文件指纹与恢复回执，源验证前置；不将旧项目建议性基线通过当升级完成。
- 完整 Skills 迁移改为显式选项，未知定制阻断；普通文档升级不虚增能力版本。
- 防漂移范围门禁复用现有 karpathy-guidelines/project-verification，不新增重叠 Skill。
- 按用户最新取舍不内置 Alembic、不新增数据库 Skill、不自动连库；迁移协作规范归既有后端/验收能力。
- 新行为、验证和限制见 references/upgrade-safety.md 与 docs/测试与验收/，当前未发布。
