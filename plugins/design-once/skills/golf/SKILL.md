---
name: golf
description: Entry point for golf CAD. Use for requests to design, model, open, import, measure, check, compare or review a mechanical part, assembly or STEP file, even if golf is not named. Opens the model in the renderer first, then routes the task to golf-cad, golf-review or golf-pages. Not for 2D drawings, game meshes, PCB layout or other CAD programs.
when_to_use: A user supplies a CAD model or asks to make or inspect one; also use when they request an interactive 3D view of a mechanical design.
---

# golf

Do the work in the main session. **If the user has given a model, or gives one at any point, show it
in the renderer before any other work, reading or question.** Only installation and required
audience/Site approval can precede the first frame. Before it, say at most “Opening your model.”
After it, give one line saying what is shown with the link, then address the task. Do not lead with
setup, a capability table or a design review.

1. For a hosted ChatGPT project, create or open the Site and obtain its Git checkout first. Ask
   before creating a Site unless the user already requested it. If the user declines hosting, work
   in a local Git repository. For local Codex or Claude Code, use the active repository. For Claude
   chat, use a local project directory.

2. Check `golf --version`. If Golf is missing, follow
   [installation guidance](../design-once/SKILL.md). Run `golf init` in the chosen project
   directory. For one or two STEP files, pass their paths to init on this first call. Golf copies
   the assets and writes a builder for each input. For an existing project, keep its authored files
   and use its pinned environment. If the session capabilities are uncertain or display fails, run
   `golf setup --check`.

3. Run `golf build` for the default model. For two STEP inputs, build each entry from
   `[tool.golf.models]` with `golf build <entry>`. Keep the imported placements. For other CAD
   formats, write a Python builder that imports `golf_py` and returns geometry. For example, return
   `golf_py.import_cad_file("assets/model.x_t").group()`. Check the build result before showing a
   model. For an existing build, `golf context` lists the available models and reports. For STEP
   revisions, see [comparison guidance](../golf-review/reference/compare.md).

4. Take the route this session supports (host detection precedes choosing a link):

   | Host                                       | First frame                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          |
   | ------------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
   | Remote Claude (Claude Code or Claude chat) | After the build, run `golf page prepare`. Edit the homepage in `pages/index.html`. Follow the first-frame artifact steps below, choosing **by tools present**, not environment. Deliver prepare's full `page` send, **then** run `golf page record --url <url> --audience private`. Deliver record's repair send only if returned. Verify its acknowledgement before claiming a frame.                                                                                                                               |
   | Claude Code / Codex local live             | After the build, start `golf live open` as a persistent background command in the same project. If `browser_reachable` is true, give `stage_url` immediately and say “Open it”; this probes only the local server, not the user's browser. If the user cannot open it, show rendered images. Never give a loopback URL to a remote user. Read `hook_setup` and tell the user if the Stop hook was installed; `golf live hook --remove` removes it on request. `golf live open --full` opens the full UI when needed. |
   | Codex Site                                 | Build in the Site checkout selected in step 1. Follow the Site deployment and readback instructions before sharing its URL.                                                                                                                                                                                                                                                                                                                                                                                          |

   First-frame artifact steps (use **one** of these tool sets; resolve document `file` and upload
   `path` to absolute local paths for tool calls, keeping served paths relative):

   | Step                              | Claude Code tools (CLI and Code tab, local or cloud)                                                                                                                                                                                                                                | Claude chat tools (web and desktop chat)                                                                                                                                                                                                                                                                                                                                                                             |
   | --------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
   | Publish                           | First call `Artifact {action:"quickstart", intent:"other", design_systems:false}`. Then `Artifact {action:"publish", file_path:<publish.file_path>, root:<publish.root>, files:<publish.files>, capabilities:<publish.capabilities>, icon:"cube"}`. Use the returned URL.           | `mcp__claude-artifacts__publish_files {title:"Golf model", icon:"cube", files:[{as:"index.html", path:<publish.file_path>}, {as:"<served path>", path:"<source path>"}, ...]}` using each served path and source path from `publish.files`. Then `mcp__claude-artifacts__declare_capabilities {slug, base_version:<publish result.version>, capabilities:<publish.capabilities>}`; keep its new version for updates. |
   | Read back                         | `Artifact {action:"list", url, scope:"files"}` then `Artifact {action:"read", url, paths:["index.html", ...]}`; check the entry and supporting files. Read the actual audience in `Artifact {action:"read", url}`'s header or publish response.                                     | `mcp__claude-artifacts__list_files {slug}`, `mcp__claude-artifacts__read_file {slug, paths:["index.html", ...]}` (at most 32 paths per call). Read `read` from `mcp__claude-artifacts__get_artifact {slug}` or `mcp__claude-artifacts__read_declaration {slug}`; check `mcp__claude-artifacts__db_rules_get {slug}` for the owner-only `golf_context` rule.                                                          |
   | Upload `page.uploads[]`           | `Artifact {action:"publish", url, asset:true, file_paths:[<upload paths>]}` (at most 25 paths); associate each returned asset id with its upload index.                                                                                                                             | `mcp__claude-artifacts__upload_asset {slug, files:[{name:<upload.name>, path:<upload.path>}, ...]}` (at most 10 paths); associate each returned `opaque_id` with its upload index.                                                                                                                                                                                                                                   |
   | Write `page.documents[]` in order | Replace `@upload:<n>` with the returned asset id in each document's JSON `file`; then `ArtifactData {action:"batch", url, writes:[{op:"set", collection:<document.collection>, doc_id:<document.id>, file_path:<document.file>}, ...]}` (at most 50 and 1 MiB total body per call). | Replace placeholders in each document's `content`; then `mcp__claude-artifacts__db_write {slug, ops:[{op:"set", path:"<document.collection>/<document.id>", data:<document.content>}, ...]}` (at most 50 per call, one call at a time; pause 2 seconds after a large call).                                                                                                                                          |
   | Acknowledge as owner              | `ArtifactData {action:"get", url, collection:"golf_context", doc_id:"runtime"}`.                                                                                                                                                                                                    | `mcp__claude-artifacts__db_get {slug, path:"golf_context/runtime"}`.                                                                                                                                                                                                                                                                                                                                                 |

   `publish.json` declares `golf_context` read/write `owner`, so only the owner's view can write its
   acknowledgement. For a new artifact, publish the tracked entry and supporting files. Read the
   actual audience before uploading geometry. For an existing URL, read the actual audience **before
   publishing or uploading**. Code's publish/read response says whether it is private; chat's `read`
   must be `owner`. These are read-only checks; the user shares in claude.ai. If the audience is
   wider than owner-only and the user did not choose it, stop sending, name who can see the page and
   ask before continuing. Substitute every asset id before writing; for an existing document supply
   `if_version` (Code) or `ifVersion` (chat). Read `acknowledgement.read` after a successful send,
   retrying for at most 30 seconds. A refused read looks like a missing document. Only `model_shown`
   with `loaded: true` and matching generation, catalog ID and model fingerprints confirms the
   complete display. For `partial`, report only entries whose fingerprints match in
   `golf_runtime.models`. `ready_no_model` confirms an empty stage. An empty stage may simply not
   have been opened: keep modelling and check the model acknowledgement when the owner opens it. A
   missing or failed model acknowledgement does not confirm a frame. Golf cannot read this DB
   itself.

   For a new model rather than an import, return geometry from the configured build function and use
   `golf build` in the same route. If modelling is about to begin without a file, open/publish a
   **private empty stage**; it shows no model. ChatGPT Chat is unsupported: suggest Codex or ChatGPT
   Work.

5. If the model acknowledgement fails, give rendered images first, then offer `golf setup diagnose`;
   use another working page route if available. For an org or public audience chosen by the user,
   use `golf page record --url <url> --audience org --confirmed-by-user` (or `--audience public`).
   Ask before replacing another session's recorded URL (`--replace-other-session` on record/send).
   With no host session id, publish a new page rather than reusing a stored URL unless the user
   supplies that URL; read its audience before publishing. On a missed send, use
   `golf page send --full`; upload before ordered documents. If a send result or the user reports a
   wider audience, say once that later versions go to that audience. Follow the audience check above
   before sends to an existing or reset URL.

6. After the first frame, load only the task's skills:

   | Task                                             | Read                                                                          |
   | ------------------------------------------------ | ----------------------------------------------------------------------------- |
   | Model, change, import, measure, render or export | [golf-cad](../golf-cad/SKILL.md)                                              |
   | Design check or comparison                       | [golf-review](../golf-review/SKILL.md) + golf-cad                             |
   | Interactive composed page                        | [golf-pages](../golf-pages/SKILL.md) + golf-cad; add golf-review for findings |

For page work, choose `../golf-cad/sessions/<profile>.md` and `../golf-pages/sessions/<profile>.md`
using the **profile returned by this session's** `golf live open`, `golf page prepare`,
`golf page record` or completed setup reply; do not use a stale project profile. For modelling
alone, no session file or setup is required. If the user asks about capabilities, run
`golf setup --check` and report its `summary`; otherwise use setup only when the chosen page route
requires it.
