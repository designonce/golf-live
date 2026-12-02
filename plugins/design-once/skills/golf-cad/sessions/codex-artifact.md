# CAD work on a ChatGPT Site

The approved Site's root (`/`) is the live 3D viewer; its top bar links project sub-pages
(`public/pages.json`). Use the root for ordinary CAD work. Connect the local live process to the
Site as described in [golf-pages](../../golf-pages/SKILL.md); after a restart in the same workspace,
reconnect with the saved write key and a fresh Site access token. New model versions,
`golf live message` progress, and `golf live post` findings/files reach the feed without a deploy.
Ask for answers in chat, not on the hosted page.

For a task-specific report, compose a page subscribed to the same golf feed. Publish only when its
structure changes. Post findings and files with `golf live post`; link the report in chat. Read
[golf-pages](../../golf-pages/SKILL.md) for Site composition.

When the user pastes a Site selection line, use it only if their message is about the model or page.
For example, `golf selection g7 v7: bracket Face(3v1), bracket Face(4v1), pin`;
`bracket_2 (bracket) Face(3v1)` names an instance first, but golf commands use the part name
`bracket`. The line adds `; N omitted` or `; N unsupported` only for nonzero counts. Check its
generation and version against the displayed model; before editing, name the version and every
selected entity id in one line and inspect each face with `golf inspect <part> --id 'Face(3v1)'`
(highlight with `golf render --part <part> --highlight 'Face(3v1)'`; highlight supports faces and
edges, not vertices). Proceed only if `omitted` is 0, the version matches and intent is clear. If
stale, omitted or unclear, or the user refers to the page without a pasted line, ask for a
new/smaller selection or a description in chat. For `unsupported`, explain that those picks were not
on the current version's model.

**Snapshot fallback:** Check `golf live status` for `site_push`. If outbound HTTPS is blocked
(`last_error_kind: "network"`) or live push is not yet connected, run
`golf site snapshot <checkout>` before deploying so `/` still renders saved models and activity from
`state.json`. Reload open Site tabs after a snapshot deployment; tell the user it is not live.
