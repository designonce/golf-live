---
name: golf-pages
description: Assembles and publishes interactive golf CAD model pages using the session feed and Cinema JS viewer. Use to show a review, compare revisions in 3D, step through changes, or share an interactive model as a live page, Claude artifact or ChatGPT Site. Not for ordinary websites, dashboards or still renders (golf-cad).
when_to_use: Use for ‘make a review page,’ ‘step through the changes on a page,’ ‘share an interactive assembly,’ or ‘publish a live page, artifact or Site.’ For viewing a model as part of modelling or review alone, start with golf, not page composition.
---

# Interactive CAD pages

Follow [golf's first-frame route](../golf/SKILL.md) before composing a page. For a page request
without new model files, use the current model and a page this session can reuse; ask for files only
if there is no usable model. With no host session id, use a new page unless the user supplies a URL.
Ask who can see a requested team page before sharing. The full UI is available with
`golf live open --full` or `golf page prepare --out page --full-ui`.

## Add what the task needs

1. Use the existing session feed for models, versions and posts. When the user needs more than the
   stage (findings, a diff, revision navigation or playback), compose an entry for **this task** on
   that feed rather than filling in a review template. See
   [feed and components](reference/feed-and-components.md) for `openFeed`, the viewer, diff, version
   list, file posts, selection and cleanup.

2. After a checked run, post findings as JSON data, for example:

   ```sh
   printf '%s\n' '{"finding":"Check the bore at the rear"}' | golf live post findings --version 2
   golf live post simulation --file golf_out/sim/run.json --version 2
   ```

   Use `golf live post findings --version 2 --clear` to withdraw the versioned post. A post updates
   the same page, including an artifact's `page` send; **do not republish for new findings or
   files** for signed-in readers. To change markup, scripts or layout on an artifact, prepare the
   composed entry and its supporting files, add them to `publish.json`, then publish a new version
   to this session's existing URL, after reading its actual audience; keep its feed and
   capabilities. Without a host session id, do not reuse a stored URL unless the user supplies it.
   Open copies reload. A signed-out artifact snapshot refresh requires a requested republish. Do not
   put secrets in posts: everyone with page access can read them. Handle artifact sends as directed
   by its session file.

3. Check the page in its actual host before giving the link: model, evidence, diff modes, posted
   content, empty/error states and selection if present. If the browser is unavailable, say the
   rendered page was not checked; offer images or files. A static HTTP server alone does not supply
   a live feed.

`golf page prepare` supplies `golf-feed.js`, the runtime and the stage's `components/viewer.js`; it
does not supply every component to a custom entry. Copy additional modules from
`.golf/pages/components/` and include custom scripts/components in an artifact's `publish.json`
before publishing. For a Site sub-page, put the runtime and copied components beside its entry. Page
helpers live in `.golf/pages/`. `golf page prepare` (or `golf setup`) writes them when missing or
from another build; prepare also writes the artifact stage folder. No setup gate is required. See
[offline starters](reference/offline-review-spin.md) if making static files.

## Evidence and conversation

For modelling and geometry commands read [golf-cad](../golf-cad/SKILL.md); for comparisons,
engineering conclusions and what remains unchecked read [golf-review](../golf-review/SKILL.md). For
review evidence use golf-review; face IDs belong to their model version, so verify them before
highlighting or editing. Hosted pages show the feature but ask and answer in **chat**, never in page
forms or threads. The local question/wake route requires verification. An artifact stage shares the
user's selection automatically. Before acting on “this face”, read the
[selection rules](reference/feed-and-components.md#selection-sharing).

## Deliver for this session

Use the working route/profile, not a previous project's record. `golf context` reports a profile
when confirmed; `golf live open` and `golf page prepare` return the provisional profile of their
route. Read only the corresponding delivery instructions:

| Route                                         | Session instructions                           |
| --------------------------------------------- | ---------------------------------------------- |
| Claude Code local                             | [claude-live](sessions/claude-live.md)         |
| Remote Claude (Claude Code or the Claude app) | [claude-artifact](sessions/claude-artifact.md) |
| Codex local                                   | [codex-live](sessions/codex-live.md)           |
| ChatGPT Site                                  | [codex-artifact](sessions/codex-artifact.md)   |

For advanced viewer calls, read [Cinema JS API](reference/cinema-api.md). For appearance changes,
read the short [style guide](reference/style-guide.md). If a **static** review or spin page is
explicitly needed, use the optional
[offline review/spin starters](reference/offline-review-spin.md); `golf bundle` and `prepare.py` are
not prerequisites for a live custom page.
