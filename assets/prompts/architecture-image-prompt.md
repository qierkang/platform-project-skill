# Architecture Image Prompt (Locale Router)

Select the prompt matching the README locale:

- Default Simplified Chinese README: `architecture-image-prompt-zh-CN.md`
- English README: `architecture-image-prompt-en.md`

After `style_direction_done`, render both versions from saved prompts with Codex-native `imagegen`. Keep their information hierarchy, dimensions, and visual style equivalent.

```text
assets/platform/architecture/zh-CN/{project-slug}-overview.png
assets/platform/architecture/en/{project-slug}-overview.png
```
