# Saved models

`golf build` publishes a model in its configured directory or the directory given by `--out`. The
manifest identifies the geometry and Python payloads with a fingerprint. A rebuild publishes to the
same directory. A failed build preserves the last successful publication.

Use `--model` to select a saved model for analysis, inspection, rendering or export. To keep two
alternatives, give them different output directories. Commands can read either model after a live
worker or page server restarts.

Geometry queries read the saved transfer file. Python analyses also load the serialized model value.
Keep Python classes used by that value importable. Use model pickles only from trusted projects.
Keep data needed to interpret the geometry on the returned model.

Each saved report records the fingerprints of its inputs. When a referenced model changes, the
project catalog marks the report stale and stops serving its overlays. Run the analysis again to
update the report. Use Git to review changes to builders, analyses and authored pages.
