---
name: golf-cad
description: Builds and changes 3D parts and assemblies as golf Python scripts; imports STEP, measures, checks contacts, renders and exports geometry. Use to make, resize, fix or export a bracket, enclosure, mount or housing, or open and measure a CAD/STEP file. Not for 2D drawings, game meshes or mesh repair; use golf-review for engineering judgement and golf-pages for interactive pages.
when_to_use: Use when asked to model a part, modify a CAD assembly, inspect a face or hole, change dimensions, import a supplier STEP file, run geometry measurements or contacts, or export STEP, STL or GLB. For judging whether fit or clearance is acceptable, use golf-review.
---

# Modelling with golf

For a new project, follow [the first-frame instructions](../golf/SKILL.md) and run `golf init`. For
an existing project, read `pyproject.toml` to find its build entry and output directory.

## Build and inspect

1. Write a build function under `src/`. Return the parts and any Python metadata the analysis needs.

   ```python
   import golf_py as g

   def build(thickness=5):
       return {"plate": g.Part.cuboid(40, 30, thickness), "material": "aluminium"}
   ```

2. Run `golf build` for the default entry. To retain a variant, use
   `golf build --param thickness=8 --out build/thick`. Each result identifies its model directory
   and fingerprint. Keep source history in Git.

3. Use `golf inspect plate --summary`, `golf features plate`, or `golf validate plate`. For a
   variant, add `--model build/thick`. Inspect IDs again after a rebuild. Render a selected face
   with `golf render --part plate --highlight '<face ID>'`. For assemblies, use
   `golf contacts --within 0.5`. See [the modelling API](reference/api.md).

4. Export STEP only when the user requests it. Use `golf export step` for the entire assembly. Add
   `--part plate` for a single part or `--model build/thick` for a variant.

## Analyse or modify a saved model

Write small functions with explicit model arguments. For the dictionary returned above:

```python
def analyse(model):
    return {"material": model["material"], "volume_mm3": model["plate"].volume()}
```

- Run `golf analyse checks.py:analyse`. The reply includes the report path and the model
  fingerprint.
- For two inputs, use named arguments such as `--model before=build/base --model after=build/thick`.
- To illustrate a change, write a separate modifier function that returns the edited model. Run
  `golf build modify.py:build --model build/base --out build/example`.
- Use the `model` pytest fixture for assertions. Each test gets an independent value from the saved
  build. Run pytest with the project interpreter.
- For STEP inputs, use `golf init model.step`. The builder returns a `golf_py.Group` with the
  imported placements. For Parasolid inputs, use `golf_py.import_cad_file(path).group()`. Review the
  import diagnostics.

## Deliver results

- For later page work, use the profile returned by the page command, not a previous session's
  profile: [claude-live](sessions/claude-live.md), [claude-artifact](sessions/claude-artifact.md),
  [codex-live](sessions/codex-live.md), [codex-artifact](sessions/codex-artifact.md). For live
  command schemas and recovery read [live commands](reference/live-commands.md). A page does not
  replace the model script or chat conversation.
- Include `golf --version` and `golf context`'s `build` (including `build.worker`, if present) in a
  golf bug report.
