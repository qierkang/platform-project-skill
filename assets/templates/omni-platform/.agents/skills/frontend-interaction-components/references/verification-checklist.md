# Interaction Verification Checklist

Run this checklist before reporting a component change complete. Evidence must come from the real page or a real component test, not from reading code only.

## 1. Dependency decision

- [ ] I inspected the owning package's `package.json`, existing design system, and installed majors.
- [ ] I reused an existing component or native control where it was sufficient.
- [ ] If I added a library: it is one of the matrix entries, for a real gap, with a stated reason.
- [ ] React peer range and Node engine are compatible; an engine warning was not ignored.
- [ ] Only needed packages were added with the project's package manager; lockfile changes are included.
- [ ] No dependency was added by scaffolding or an upgrade; those add guidance only.
- [ ] No duplicate library/family/major was introduced for the same responsibility.

## 2. Behavior checks

For each component used, exercise the relevant recipe in [`interaction-recipes.md`](interaction-recipes.md):

- [ ] Keyboard-only path works end to end and focus returns correctly.
- [ ] Loading, empty, error, success, disabled, permission, and stale-data states appear where applicable.
- [ ] Async actions show pending feedback, prevent duplicate submit, and ignore/abort stale responses.
- [ ] Success, failure, retry, and cancel flows are verified.
- [ ] No secrets/OTPs/tokens/file contents are logged or persisted.

## 3. Accessibility and motion

- [ ] Semantic roles/names and visible focus are present.
- [ ] Escape closes transient layer and focus returns to trigger.
- [ ] `prefers-reduced-motion` path is checked; animation is not required for task success.
- [ ] Motion is purposeful and not continuous; reduced-motion removes non-essential movement.
- [ ] Component cleanup is verified for rapid mount/unmount and route changes.

## 4. Responsive and performance

- [ ] Desktop and narrow mobile viewports are checked (at least the project's required desktop and mobile viewport evidence).
- [ ] Floating layers flip/shift inside the viewport; no horizontal page scroll.
- [ ] Touch targets and keyboard interaction remain usable.
- [ ] Large data uses the chosen pagination/virtualization strategy; no unbounded render.
- [ ] Layout is stable while loading and while numbers load/animate.

## 5. Project evidence

1. Run the affected package build and available tests.
2. Run the actual page in a browser and record the relevant evidence under `screenshots/` or the project's allowed evidence directory.
3. Update `docs/测试与验收/frontend-experience.json` only with real results, then run:

   `bash scripts/util-verify-frontend-experience.sh`

4. The gate requires the checks `task_clarity`, `data_semantics`, `keyboard`, `visible_focus`, `responsive`, `reduced_motion`, `stable_layout`, `motion_cleanup`, and `large_data_strategy`, plus all seven states and both viewports.
5. The report should name: the selected Profile(s), the library or native control chosen, why the existing system was insufficient, the actual commands run, and what was **not** verified.

Do not claim a component interaction passed because the build or TypeScript check passed. Do not claim browser verification without the recorded run evidence.
