---
name: golf-cad
description: Builds and changes 3D parts and assemblies as golf Python scripts; imports STEP, measures, checks contacts, renders and exports geometry. Use to make, resize, fix or export a bracket, enclosure, mount or housing, or open and measure a CAD/STEP file. Not for 2D drawings, game meshes or mesh repair; use golf-review for engineering judgement and golf-pages for interactive pages.
when_to_use: Use when asked to model a part, modify a CAD assembly, inspect a face or hole, change dimensions, import a supplier STEP file, run geometry measurements or contacts, or export STEP, STL or GLB. For judging whether fit or clearance is acceptable, use golf-review.
---

# Modelling with golf

Follow the [golf entry skill](../golf/SKILL.md) for the first frame; this skill owns geometry
operations after it. A golf script runs in a project folder, calls `show(part, "name")` for each
part to keep, and records a version in `golf_out/`. Classes such as `Part`, `Sketch`, `Axis`,
`Plane` and `Location` are already in scope: do not import golf. For design judgement use
[golf-review](../golf-review/SKILL.md); for interactive pages use
[golf-pages](../golf-pages/SKILL.md).

## Run and revise

1. Write or edit `part.py` using [the modelling API](reference/api.md). For example:

   ```python
   plate = Part.cuboid(40, 30, 5)
   plate.hole([Location.translation(0, 0, 2.5)], radius=2)
   show(plate, "plate")
   ```

2. Run `golf run part.py --label first`. Read the validation and metrics for each part; view the
   preview in the version's folder and script images in `renders/script/`. Only a valid run becomes
   current. A failed run is recorded without replacing the last good version.

3. Inspect the part with `golf inspect plate --summary`, or omit `--summary` for face and edge ids.
   Use `golf features plate` for holes and thin walls,
   `golf render --part plate --highlight 'Face(3v1)'` for a face, or
   `golf render --show-feature 'plate:Hole(1v3)'` for an automatic section. IDs belong to one part
   and version; inspect before using them after an edit. A section clips the view, not the part. See
   [workflow](reference/workflow.md) for view, validation and feature details;
   [entity ids](reference/ids.md) for selectors.

4. For an assembly, use `golf contacts`; `--within 0.5` includes near pairs and
   `--between A --between B` measures distance even when far apart. For a before/after change, use
   `show(diff(before, after))`: removed material is red, added green. Read
   [comparison guidance](../golf-review/reference/compare.md) for the appropriate checks.

5. Change the script or rerun `golf run part.py --param name=value`. Top-level number, text,
   boolean, list and tuple assignments are parameters. Quote JSON lists/objects for the shell, for
   example `--param 'BOLTS=[[25,26],[-40,-90]]'`; values retain the script's parameter types and
   tuple structure. Validate again; export with `golf export step` (or `stl`, `glb`) when ready.

## Other scripts and inputs

| Kind       | Top-level declaration                                                    | Command                       | Reads                                                         | Result                          |
| ---------- | ------------------------------------------------------------------------ | ----------------------------- | ------------------------------------------------------------- | ------------------------------- |
| Definition | neither                                                                  | `golf run part.py`            | its own inputs                                                | new version                     |
| Modifier   | `modifies = "current"`                                                   | `golf run modifier.py`        | source parts as `parts["plate"]`                              | new version derived from source |
| Analysis   | `analyses = "current"` or `analyses = {"before": 2, "after": "current"}` | `golf analyse tests/check.py` | source parts as `parts["plate"]` or `parts["after"]["plate"]` | checks, no model version        |

A modifier can target a saved version or definition file instead of `"current"`; use `--on 3` or
`--on after=3` to override without changing the script. An analysis calls
`check("clearance", passed)`; `golf test` runs the analyses in `tests/`. Changes to source scripts
or unrecorded inputs require another run. See
[workflow](reference/workflow.md#modifiers-and-analyses) for targets, forks and results.

For the first STEP import, use the script and timeout in
[golf's first-frame instructions](../golf/SKILL.md); for later imports, use
`import_step_file(path).fork_parts()` and `show` each part. The run reply's `step_imports` reports
repairs. Open surfaces are sheets, not solids; read [Files](reference/api.md#files) for sewing and
thickening. `import_cad_file(path)` also reads other CAD formats; Parasolid-based formats can use
`parasolid_importer="golf_xt"`. Inspect the import's `warnings()` for omitted faces or components.

## Recover and deliver

- Use `golf context` to see the current version and recent failures; `golf recover <version>`
  returns to an earlier valid model. A local command may rerun the saved script to restore parts;
  avoid side effects and unrecorded changing inputs. See [restoring](reference/restoring.md) and
  [errors](reference/errors.md).
- For later page work, use the profile returned by the page command, not a previous session's
  profile: [claude-live](sessions/claude-live.md), [claude-artifact](sessions/claude-artifact.md),
  [codex-live](sessions/codex-live.md), [codex-artifact](sessions/codex-artifact.md). For live
  command schemas and recovery read [live commands](reference/live-commands.md). A page does not
  replace the model script or chat conversation.
- Include `golf --version` and `golf context`'s `build` (including `build.worker`, if present) in a
  golf bug report.
