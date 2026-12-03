---
name: golf
description: Opens supplied CAD files in a 3D viewer and builds or measures parts with Golf Python scripts. Use for CAD models, assemblies and STEP files, even if the user does not name Golf.
when_to_use: Use when the user supplies a CAD file or asks to make, open or inspect a mechanical model.
---

Open the supplied model first. For a new project, write the script and run Golf in the current
folder. Keep the original file path and extension. For Parasolid, SolidWorks, Solid Edge and NX, use
`import_cad_file`. The import group keeps the assembly and placements.

```sh
cat > import_model.py <<'PY'
show(import_cad_file("<supplied CAD path>").group())
PY
golf run import_model.py --no-preview > run.json
```

For STEP, call `show(import_step_file(path).group())`. For STL, call `show(import_stl_file(path))`.
Use unused paths for the script, reply and stage. For multiple inputs, pass a distinct name as the
second argument to `show`. If Golf is missing, use [design-once](../design-once/SKILL.md).

## Show the model

- **Remote Claude** — append the preparation command from [Claude artifact](#claude-artifact) to the
  same shell call as the import.
- **Local Claude Code or Codex** — run `golf live open` in the background. If the browser can reach
  it, give the user the returned `stage_url`.
- **Remote Codex** — show an image from `golf render --view iso`. If the user approves a private
  Site, run `golf setup` and follow its Site steps.

### Claude artifact

If the artifact tools need discovery, load their schemas while the import runs.

```sh
golf page prepare --out golf-stage > page.json && python3 -m json.tool --compact page.json
```

Use the complete `page.json` for all the following calls. For each served path in `publish.entry`
and `publish.files`, use `folder` from the reply to form its absolute source path. Publish a new
private artifact and use its URL.

1. If `mcp__claude-artifacts__publish_files` is available, pass `files` as
   `[{as: served_path, path: absolute_path}, ...]`. Then call `declare_capabilities` with the
   returned `slug`, `base_version` set to its `version`, and `publish.capabilities`. If the session
   offers `Artifact`, use its quickstart then publish with `file_path`, `root`, a map of served
   paths to source paths in `files`, and `publish.capabilities`.
2. Use the publish response to check the audience. If it confirms owner-only access, send the
   prepared `page` immediately. If the response omits the audience, read the artifact. If it is
   shared, ask before sending. `page.uploads[].path` and `page.documents[].file` are absolute paths.
   Upload `page.uploads` in order with `upload_asset {slug, files: page.uploads}`, or
   `Artifact {action:"publish", url, asset:true, file_paths:[...]}`.
3. Replace each `@upload:<n>` in the prepared documents with the corresponding returned asset ID.
   With MCP, use each `opaque_id` and call
   `db_write {slug, ops:[{op:"set", path:"collection/id", data:content}, ...]}`. With
   `ArtifactData`, replace the IDs in each JSON file and use
   `{action:"batch", url, writes:[{op:"set", collection, doc_id, file_path}, ...]}`. Keep document
   order.
4. After the write completes, read `golf_context/runtime` with `db_get` or `ArtifactData`. A
   matching `model_shown` confirms the displayed version. If the request was to open the model,
   reply with the link and any import warning. If the acknowledgement is absent, report that display
   is unconfirmed.

If the user wants to update that artifact, use the
[artifact session guide](../golf-cad/sessions/claude-artifact.md). If the stage fails to load, show
a rendered image.

## Work with the model

Read `run.json` for the saved metrics and warnings. Use Python to calculate derived values. Use
[Golf scripts](../golf-cad/SKILL.md) to build, edit and measure. Use
[golf-review](../golf-review/SKILL.md) for design judgement and [golf-pages](../golf-pages/SKILL.md)
for a composed page.
