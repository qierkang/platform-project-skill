# Taste Visual Direction TDD Evidence

## Scope

The change selectively strengthens the existing project-local `taste-visual-direction` adaptation. It does not install the upstream repository, add runtime dependencies, change Profile ownership, or alter the formal image backend.

## User Journey

As a generated-project maintainer, I want brand and H5 production UI work to load a fact-based visual-direction workflow, so that redesigns avoid generic output without overwriting the existing stack, content, prototype workflow, or raster gates.

## RED

Command:

```bash
bash scripts/run-derived-regression.sh
```

The first RED stopped at `Taste visual-direction adaptation` because the derived project did not contain `references/visual-direction-workflow.md`. A second RED reported `Taste workflow reference checksum is missing` after the workflow test required supply-chain coverage for the new reference.

## GREEN

The same command completed with exit code 0 and emitted `STATE=regression_done`. The derived total validator emitted `STATE=validation_done`.

| Guarantee | Test target | Type | Result |
|---|---|---|---|
| A derived project contains the Taste workflow and template AGENTS routing | `scripts/run-derived-regression.sh` Taste adaptation section | integration | PASS |
| Brand production routes load Taste while data routes do not | deterministic Profile assertions | integration | PASS |
| The reviewed upstream commit and v1/v2 source paths remain pinned | vendor-lock assertions | integration | PASS |
| Modified Taste `SKILL.md` or workflow reference content fails checksum validation | vendor tamper assertions | negative integration | PASS |
| Reference checksum paths cannot traverse into another Skill | vendor reference path assertion | security regression | PASS |

## Coverage And Gaps

This repository has no line-coverage runner for its shell-derived integration harness, so percentage coverage is not applicable. The directly affected derivation, Profile selection, checksum, path-boundary, baseline, asset, visual-acceptance, README, and Compose gates ran. Runtime UI aesthetics still require project-specific browser and human review; the Skill workflow cannot prove visual quality during initialization.
