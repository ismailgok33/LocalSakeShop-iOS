# LLM-as-Judge Rubric — rendered UI visual intent

The judge scores a **rendered screenshot** (a committed snapshot baseline) against the view's **intent**
— the spec contract for what must be visually true — plus the accessibility / no-truncation rules in
CLAUDE.md. Each criterion is scored **0** (absent/violated), **0.5** (partial), or **1** (fully met),
then weighted. Aggregate = Σ(weight × score). A case **PASSES** when aggregate ≥ the suite threshold
(`evals/thresholds.json`, `visual`) **and** no `blocker` criterion scores 0.

The judge reads the image (the harness renders it) plus the golden case's stated intent, and scores only
what is **visible**. It **must cite visual evidence** for any score below 1 (e.g. "the address line is
clipped at the right edge", "only 3 of 5 stars are filled"), and must not award a score it cannot justify
from the image.

| # | Criterion | Weight | blocker? | 1.0 means |
|---|-----------|:------:|:--------:|-----------|
| 1 | **Required elements present** — every element the intent lists is visible (e.g. name, address, rating; detail adds picture/description/website) | 0.25 | ✅ | All intent elements rendered |
| 2 | **No truncation or clipping** — text fully visible, especially CJK and at Dynamic Type accessibility sizes (CLAUDE.md: CJK must never truncate) | 0.20 | ✅ | Nothing cut off, ellipsised, or overflowing its frame |
| 3 | **Rating reads correctly** — the star rating visually matches the intended value (N of 5) | 0.15 | — | Filled / partial stars match the stated rating |
| 4 | **Correct state surface** — the screen shows the state the intent names (loading skeleton / empty message / error + Retry / loaded content) with its affordance | 0.15 | — | Right surface for the state (e.g. Retry present on error) |
| 5 | **Layout coherent** — sensible spacing/alignment; no overlap, no clipped frames, elements not crammed | 0.10 | — | Clean, legible composition |
| 6 | **Localization intact** — non-Latin text renders as glyphs (no boxes / mojibake / "?") and the layout adapts to it | 0.10 | — | CJK renders correctly and fits |
| 7 | **Contrast & legibility** — text is readable against its background (approximate WCAG sense) | 0.05 | — | Comfortably legible |

The judge's output conforms to [`schema/result.schema.json`](schema/result.schema.json) — the same schema
the code rubric uses, with `suite: "visual"` and `case: <golden case name>`.
