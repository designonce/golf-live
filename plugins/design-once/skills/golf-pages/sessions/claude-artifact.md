# Composed page on a Claude artifact

Keep the page from this session and its URL; without a host session id, do not reuse a stored URL
unless the user supplies it. Before republishing to an existing URL, follow
[the audience check](../../golf-cad/sessions/claude-artifact.md#after-the-first-frame). To change
its structure, prepare a new entry with the feed and components in
[feed and components](../reference/feed-and-components.md); add all new scripts to `publish.json`
and republish **to the same URL**. If `Artifact` is available, use
`Artifact {action:"publish", url:<recorded URL>, file_path:"<stage>/index.html", root:"<stage>", files:{"<served path>":"<source path>", ...}, capabilities:<publish.capabilities>}`
with **all** supporting files in the map; publishing only a non-HTML support file is refused. If the
MCP tools are available, use
`mcp__claude-artifacts__publish_files {slug:<recorded slug>, base_version:<current version>, files:[{as:"index.html", path:"<stage>/index.html"}, {as:"<changed served path>", path:"<source path>"}, ...]}`;
patch mode keeps unchanged files and capabilities. Include `shared_live` for an approved shared
page; if changing capabilities, call
`mcp__claude-artifacts__declare_capabilities {slug, base_version:<latest version>, capabilities:<whole publish.capabilities>}`
first, and use its returned version for the publish. After publishing, read back the files and
audience using the available tools. A publish reloads open copies. Model revisions, findings and
files arrive as data without republishing. Do not start with an offline review/spin template unless
a static handoff is requested.

For the first publication, follow [golf](../../golf/SKILL.md#claude-artifact). For later updates,
repair and reset, follow the
[golf-cad artifact procedure](../../golf-cad/sessions/claude-artifact.md). Apply it to every `page`
send returned by a command, including `golf live post`.

Post checked findings as JSON and file data using
[posts and file posts](../reference/feed-and-components.md). Render post text as text, never HTML,
and exclude secrets. Hosted questions and answers belong in chat, not on the artifact. For feature
picks add `shareSelection` and follow the
[host-specific selection transport](../../golf-cad/sessions/claude-artifact.md#selection-sharing-and-resets)
and [selection rules](../reference/feed-and-components.md#selection-sharing); an ordinary page
comment is not an agent message.
