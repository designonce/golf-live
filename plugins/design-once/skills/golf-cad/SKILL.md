---
name: golf-cad
description: Builds, changes and measures mechanical geometry with Golf Python scripts. Use for modelling, dimension and geometry questions, or CAD export.
when_to_use: Use when writing a model, modifier or analysis script.
---

If the user supplied a model, use [golf](../golf/SKILL.md) to display it first. Golf classes and
functions are in scope inside scripts.

## Build or edit

Write a definition and run `golf run model.py`.

```python
plate = Part.cuboid(40, 30, 5)
plate.hole([Location.translation(0, 0, 2.5)], radius=2)
show(plate, "plate")
```

Each `show(part, name)` keeps a named part. The run gives its version, metrics, validation and
import warnings. A valid run becomes current. A drawable invalid run can still appear in the viewer.
In a modifier, set `modifies = 1` to edit forks of the named version in `parts`. For a parameter
change, edit the script or use `golf run model.py --param name=value`.

## Read a version

The saved run reply contains `parts[].metrics`, including volume, surface area and bounding box.
Read its `validation`, `metrics.errors` and `warnings` for any missing results. Lengths are in
millimetres.

If you need a new measurement, use an analysis. Set `analyses` to the displayed version number,
including for imports that failed validation.

```python
analyses = 1
for name, part in parts.items():
    print(name, part.bounding_box().size())
```

Run `golf analyse measure.py` and read `output`. An analysis leaves the model version in place. If
the version number is unknown, use `golf context`. If a result is unavailable, report the reason and
label any estimate.

[Thin-wall detection](reference/api.md#features) finds local manufacturing risks.

Use the [script API index](reference/api.md) to find the methods for your task. For two versions,
saved results or script targets, read
[modifiers and analyses](reference/workflow.md#modifiers-and-analyses).

Export a checked model with `golf export step`, `golf export stl` or `golf export glb`. For a failed
command, see [errors](reference/errors.md) or [restoring](reference/restoring.md). For page updates,
read the appropriate [session instructions](../golf-pages/SKILL.md#session).
