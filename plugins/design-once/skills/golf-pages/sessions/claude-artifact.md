# Composed page on a Claude artifact

Keep the page from this session and its URL; without a host session id, do not reuse a stored URL
unless the user supplies it. Before republishing to an existing URL, follow
[golf's audience check](../../golf/SKILL.md). To change its structure, prepare a new entry with the
feed and components in [feed and components](../reference/feed-and-components.md); add all new
scripts to `publish.json` and republish **to the same URL**. With Claude Code tools, use
`Artifact {action:"publish", url:<recorded URL>, file_path:"<stage>/index.html", root:"<stage>", files:{"<served path>":"<source path>", ...}, capabilities:<publish.capabilities>}`
with **all** supporting files in the map; publishing only a non-HTML support file is refused. With
Claude chat tools, use
`mcp__claude-artifacts__publish_files {slug:<recorded slug>, base_version:<current version>, files:[{as:"index.html", path:"<stage>/index.html"}, {as:"<changed served path>", path:"<source path>"}, ...]}`;
patch mode keeps unchanged files and capabilities. Include `shared_live` for an approved shared
page; if changing capabilities, call
`mcp__claude-artifacts__declare_capabilities {slug, base_version:<latest version>, capabilities:<whole publish.capabilities>}`
first, and use its returned version for the publish. For both sets, check the files and audience
again after publishing using the [first-frame readback calls](../../golf/SKILL.md). A publish
reloads open copies. Model revisions, findings and files arrive as data without republishing. Do not
start with an offline review/spin template unless a static handoff is requested.

For the first publication, record and acknowledgement, follow
[golf's first-frame order](../../golf/SKILL.md): deliver prepare's initial send, record the URL,
then deliver record's repair send only if returned. For later updates, repair and reset, follow the
[golf-cad artifact procedure](../../golf-cad/sessions/claude-artifact.md). Apply it to every `page`
send returned by a command, including `golf live post`. Do not claim a page is current until its
send and readback succeed.

Post checked findings as JSON and file data using
[posts and file posts](../reference/feed-and-components.md). Render post text as text, never HTML,
and exclude secrets. Hosted questions and answers belong in chat, not on the artifact. The stage and
any page that loads its viewer with `loadViewer` share the user's picks automatically; follow the
[host-specific selection transport](../../golf-cad/sessions/claude-artifact.md#selection-sharing-and-resets)
and [selection rules](../reference/feed-and-components.md#selection-sharing); an ordinary page
comment is not an agent message.
