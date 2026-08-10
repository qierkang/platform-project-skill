# Optional Subproject Image Prompts (English)

Use Codex-native `imagegen` only after `assets/style-direction.md` passes validation and the owning subproject has real interfaces or stable module boundaries. Every formal prompt inherits the project visual direction; plan UI views with Cover/product composition and module relationships with Infographic information structure. Use English labels, preserve code identifiers where useful, and do not invent unimplemented capabilities. Enable XHS cards or Comic narratives only inside user-confirmed optional scope.

- `front-ui`: Admin key-screen composition with navigation, workspace, primary actions, and loading/empty/error/disabled states.
- `front-module-map`: Admin ownership and dependency map across pages, state, API clients, and shared components.
- `mobile-ui`: Mobile key-screen composition with narrow-layout and touch interactions based on real tasks.
- `mobile-module-map`: Mobile ownership and dependency map across screens, state, APIs, and device capabilities.
- `server-ui`: Generate only when a real operations interface, API console, or administration page exists; otherwise skip it.
- `server-module-map`: Server boundaries across routes, application services, domain behavior, persistence, and external integrations.

Register the image in `asset-manifest.json.extra`, complete human visual acceptance, and then update the owning subproject README.
