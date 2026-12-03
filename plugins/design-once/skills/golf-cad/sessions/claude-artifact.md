# One live page on a Claude artifact

Use one page URL per session. Publish the renderer-only stage first; when the user requests a
composed page, keep the same feed and URL. Publish again only to change page structure; model
versions, findings and files arrive as data. Ask for answers in chat, never with questions or reply
boxes on the artifact. For a composed page, read [golf-pages](../../golf-pages/SKILL.md).

## After the first frame

Use [golf](../../golf/SKILL.md#claude-artifact) for the first publish and model send. Before editing
or posting to the existing URL, read the actual audience. Ask before sharing with a wider audience.
Record the URL with `golf page record --url <url> --audience private`. For an approved shared page,
use `--audience org` or `--audience public` with `--confirmed-by-user`. Ask before taking over a
page owned by another session with `--replace-other-session`.

If recording returns a `page` send, deliver it. Use the same upload and document steps as the first
send. If a document already exists, read its version and pass `ifVersion` with the MCP write or
`if_version` with the ArtifactData write. Read the runtime acknowledgement after each send to the
owner view.

## Post and send changes

- `printf '%s\n' '{"finding":"Check this bore"}' | golf live post findings` posts JSON content.
  `golf live post <name> [--version N] [--clear]` uses a name matching `[a-z0-9][a-z0-9._-]{0,63}`.
  `--version` associates it with a model version; `--clear` removes it. Render posts as text, not
  HTML; do not put secrets in them. To post a file, use
  `golf live post simulation --file golf_out/sim/run.json --version N`; the page receives a file
  reference. Split large content across posts, not model bytes inside post JSON. See
  [golf-pages](../../golf-pages/SKILL.md) for page composition and feed components.
- After **every** CAD command, `golf live message`, `golf live post` or `golf live close`, inspect
  the reply. If it has `page`, deliver it before the next command, even after an error or no model
  change. Use the upload and ordered-document recipe in
  [golf's artifact steps](../../golf/SKILL.md#claude-artifact), including placeholder replacement
  and conditional writes. With no `page` field there is nothing to send. For an audience change
  reported by a send or the user, follow the audience checks in this guide.
- If any upload or write fails or a send was skipped, do not claim the page is current. Run
  `golf page send --full`, upload and write its full checkpoint in the same order; inspect
  `golf page status` and the acknowledgement again. Do not republish just to repair data.

## Selection, sharing and resets

- Only use a selection for a message about the page or geometry. Read the owner's selection with the
  available tools. Use
  `ArtifactData {action:"get", url, collection:"golf_context", doc_id:"selection"}`, or use
  `mcp__claude-artifacts__db_get {slug, path:"golf_context/selection"}`. A refused read looks like a
  missing document. If the user's message includes a selection, use it instead of the DB document.
  Check `generation` and `version` against the displayed model. Before editing, state the version
  and every selected entity id; proceed only when `omitted` is 0 and the intent is clear. If
  `unsupported > 0`, explain that those picks were not on the current model. Ask for a fresh/smaller
  selection when it is stale, omitted or unclear. Inspect a picked face with
  `golf inspect <part> --id 'Face(3v1)'`; highlight faces or edges with
  `golf render --part <part> --highlight 'Face(3v1)'`. Selection sharing may fail: ask the user to
  select again or describe it in chat. A page published without selection support needs one
  structural republish with all capabilities; no republish is needed to send a selection.
- Everyone with access to a shared page sees the entire run and posts. Follow the audience check in
  this guide before publishing to an existing URL or writing after reset. One approval covers later
  changes in that session. For chat updates to an approved shared artifact, pass its actual audience
  as `shared_live` where accepted. On refusal, stop; never lower the audience or bypass the refusal.
- Signed-out visitors see saved state from the last publish, not a model, live DB changes or
  playable recordings. Show the snapshot time if available; refresh it by publishing only when
  requested.
- After a remote Claude session reset, restore golf and project/page source files as needed. Without
  a host session id, publish a new page unless the user supplies a URL; never reuse the stored URL
  automatically. For a user-supplied URL, read its actual audience and obtain approval if wider than
  owner-only before publishing or writing. Run
  `golf page record --url <same-url> --audience private|org|public`, with `--confirmed-by-user` for
  shared audiences and `--replace-other-session` only after approval to take over.
  `golf setup --page <same-url>` is a legacy alias that accepts those confirmation flags. Recording
  does not publish a check page. Deliver any full send returned when its feed is behind; the new
  generation does not recover older models.
