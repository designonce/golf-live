---
name: golf-pages
description: Composes interactive CAD pages with the Golf feed and Cinema JS viewer. Use when the user asks for a custom review, playback or comparison page.
when_to_use: Use when the user asks for an interactive page with more than the model viewer.
---

Show the model first with [golf](../golf/SKILL.md). For a composed page, reuse the session feed and
viewer. Read [feed and components](reference/feed-and-components.md) for the pieces the page needs.
For geometry or analysis use [golf-cad](../golf-cad/SKILL.md). For design judgement use
[golf-review](../golf-review/SKILL.md).

- Use `golf live post findings --version 2 < findings.json` to send JSON findings with a version.
- If an artifact changes layout or scripts, republish its files to the same URL. Send model
  revisions and findings as data.
- Open the page in its host and make sure that its model and controls work before giving the link.
- Keep hosted questions and answers in chat. Check the version before using a viewer selection.

`golf page prepare` writes the stage and runtime. It also writes helpers under `.golf/pages/`. Copy
the components the page needs and include all of them in its publication. Read the
[Cinema JS API](reference/cinema-api.md) for viewer calls and the
[style guide](reference/style-guide.md) for appearance. For a static handoff, see the
[offline starters](reference/offline-review-spin.md).

## Session

| Route             | Instructions                                   |
| ----------------- | ---------------------------------------------- |
| Local Claude Code | [claude-live](sessions/claude-live.md)         |
| Remote Claude     | [claude-artifact](sessions/claude-artifact.md) |
| Local Codex       | [codex-live](sessions/codex-live.md)           |
| ChatGPT Site      | [codex-artifact](sessions/codex-artifact.md)   |
