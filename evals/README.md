# Evals — measuring the pipeline's output quality

"Metrics, not vibes." These evals score what our skills/agents *generate* against CLAUDE.md, so a
prompt or model change is measurable **before it ships**.

## How it works
1. **Golden set** (`golden/<suite>/*`): an input the skill receives (`*.input.md`) paired with the
   expected output *shape* (`*.expected.md`). Shapes, not exact bytes — we judge structure + rules.
2. **LLM-as-judge** (`rubric.md`): a weighted rubric scores the generated artifact 0–1 with cited
   evidence, emitting JSON that conforms to `schema/result.schema.json`.
3. **Thresholds** (`thresholds.json`): a suite passes at aggregate ≥ its threshold with no blocker at
   0; CI fails on a drop below threshold or a regression beyond tolerance vs the recorded baseline.

## Running
`/eval` (the skill) drives a suite end-to-end and appends the run to the AI-usage telemetry log that
`/sync-readme` renders. In CI, the same entrypoint runs on every change to `.claude/**` or `evals/**`
(wired in M6) and gates the merge.

## Suites
- **scaffold-module** — does `/scaffold-module` produce a dependency-rule-clean, one-type-per-file,
  test-wired SPM package from a module spec? (Golden: `SakeDomain`.)
