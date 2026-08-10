# Style Previews

This temporary area holds five low-resolution `16:9` candidates for the same project-overview hero and their saved prompts.

- Write verified facts to `project-overview-brief.md` before prompt generation.
- Save prompts under `prompts/` and include the current brief sha256 in each prompt.
- Generate five distinct style/rendering/composition families at `normal` / `1K`.
- Prefer parallel or backend-batch rendering when supported; record manifest entries serially after the independent renders finish.
- At most one candidate may be dark navy/cyan neon; it is never the default without brand evidence.
- Record each candidate with `<platform-project-skill>/scripts/record-style-preview.py`.
- Record each image's ISO start/end time, elapsed seconds, generation mode, average duration, and total wall-clock time.
- These files must not enter `asset-manifest.json`, production README files, or `visual-acceptance.json`.

After displaying all five candidates with style metadata and timing, stop and wait for the user. Do not create `../style-direction.md` until the one-time visual confirmation.
