---
name: golf-review
description: Reviews CAD designs for fit, interference and revision changes. Use when the user asks for engineering judgement.
when_to_use: Use when the user asks whether parts fit or what changed between revisions.
---

Show supplied models with [golf](../golf/SKILL.md). Keep the files' original placements. Use
[an analysis script](../golf-cad/SKILL.md#read-a-version) to measure the parts in question.

- For fit or interference, measure the named interface. Use the user's tolerances.
- For revisions, establish part identity and alignment before measuring shape changes. Read
  [comparison guidance](reference/compare.md).
- For a wider review, inspect the affected parts and interfaces. Read
  [engineering judgement](reference/engineering.md).

State the findings, measurements, assumptions and scope in chat. If the user asks for an interactive
review, compose it with [golf-pages](../golf-pages/SKILL.md).
