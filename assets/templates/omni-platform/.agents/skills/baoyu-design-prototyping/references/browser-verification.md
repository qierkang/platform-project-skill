# Browser Verification

Every prototype must be served over HTTP and verified in a real browser. Do not rely on `file://` for multi-file artifacts.

## Required Checks

1. Start or reuse a local server rooted at the project directory.
2. Open `docs/product/design/prototypes/<slug>/index.html` through localhost.
3. Check the browser console for runtime, resource, CSP, and accessibility-relevant errors.
4. Exercise primary navigation, forms, overlays, validation, loading, error, success, disabled, and permission behavior that exists in scope.
5. Inspect at least one desktop and one mobile viewport.
6. Test keyboard traversal, visible focus, escape/close behavior, and focus restoration.
7. Check long text, empty data, dense data, and reduced-motion behavior.
8. Save current desktop and mobile screenshots under `evidence/`.

## Manifest

Create `prototype-manifest.json` with at least:

```json
{
  "schema_version": 1,
  "artifact": "prototype",
  "status": "draft",
  "scope": "",
  "design_system": "docs/product/design/DESIGN.md",
  "entry": "index.html",
  "runtime": "self-contained",
  "viewports": {
    "desktop": "pending",
    "mobile": "pending"
  },
  "checks": {
    "console": "pending",
    "keyboard": "pending",
    "states": "pending",
    "responsive": "pending",
    "reduced_motion": "pending"
  },
  "evidence": [],
  "reviewer": null,
  "reviewed_at": null
}
```

Automated verification may move checks from `pending` to `pass` or `fail`, but only explicit user review may change `status` to `approved`. A prototype approval is not `frontend_experience_done`; production implementation requires its own build and browser evidence.
