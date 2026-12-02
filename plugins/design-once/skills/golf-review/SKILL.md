---
name: golf-review
description: 'Judges mechanical evidence: what changed between model or STEP revisions, whether parts fit, clash or leave gaps, and which findings matter. Use for a design review, a fit or interference check, or a what-changed question about CAD models. Not for code, document, drawing or image review. Use golf-cad for geometry checks; golf-pages for a requested page.'
when_to_use: Use for “what changed between these revisions?”, “do the parts clash?”, “does it fit?”, “review the mounting design”, or “is this ready to release?” Not for running geometry operations alone or reviewing source code, documents or images.
---

# Reviewing with golf

Follow [golf's first-frame route](../golf/SKILL.md), including its two-input script when applicable.
Use [golf-cad](../golf-cad/SKILL.md) to collect measurements and run geometry checks. Read
[engineering judgement](reference/engineering.md) for how to assess evidence; read
[comparison guidance](reference/compare.md) when revisions, matches or features affect the answer.

Start with a summary of the current version. Save `summary.py` in the project and run
`golf analyse summary.py`. The script uses `Part.bodies()`, `bounding_box().size()`, `volume()` and
`is_valid()` from golf_py; `parts` is provided by the current-version analysis:

```python
analyses = "current"
for name, part in parts.items():
    print(name, "bodies:", len(part.bodies()), "size_mm:", part.bounding_box().size(),
          "volume_mm3:", part.volume(), "valid:", part.is_valid())
```

For two **STEP assembly files**, first establish identity and placement with
`golf compare-assemblies OLD NEW` using project-local copies of the originals; report movement
separately. For saved golf versions, establish identity and shared coordinates from their saved
scripts/parts instead; `compare-assemblies` does not accept version numbers. Only after a shared
frame is established, show a diff and order changed regions by size. Read import warnings and report
incomplete evidence. Then scale to the request:

| Request                                     | Next checks                                                                                                                                                                                                                                                                        |
| ------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| “Look at this”                              | Stop at the summary pass; note obvious concerns as questions, not verified failures.                                                                                                                                                                                               |
| “What changed?” or a targeted fit question  | Classify relevant changed regions; check overlaps only for new-revision pairs near a change or the requested interface. State what was not checked.                                                                                                                                |
| “Ready to release?” or explicit full review | Examine all changed regions, affected unchanged and carried parts, and overlaps in both revisions; check assumptions for each hole pattern and interface. Ask a separate reviewer to verify findings when the session supports one, or say that independent review is unavailable. |

For a full review, use a separate reviewer when the session supports one; otherwise verify findings
against their sources yourself and state that independent review was unavailable. For a narrower
check, use a separate reviewer only when requested. Quote the supporting golf command result for
every number or pass/fail claim; label estimates, assumptions and untested pairs. Do not create
persistent tests unless the user wants the check kept. Do not write review telemetry (`times.md`,
`friction.md`, `friction.jsonl`, `repro/`) in the user's project without an explicit opt-in.

For a requested interactive review, use [golf-pages](../golf-pages/SKILL.md) for publishing and
host-specific questions. A review in chat does not need a composed page; offline sweep notes are not
a prerequisite for a live review.
