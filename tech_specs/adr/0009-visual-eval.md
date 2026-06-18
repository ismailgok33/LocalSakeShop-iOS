# ADR-0009 — AI visual eval (advisory VLM judge over snapshot baselines)

**Status:** Accepted — extends the eval model of [ADR-0004](0004-swift-testing-and-snapshots.md)
(deterministic pixel snapshots still stand; this adds a *second*, semantic judge over the same images)
and reuses the LLM-as-judge infrastructure of the code `/eval` suite ([`evals/`](../../evals/)).

## Context

Pixel snapshot tests (ADR-0004) answer *"did this rendering change?"* — byte-for-byte against a committed
baseline. They are deterministic and precise, but two gaps remain:

1. **They don't run in CI.** Pixel baselines aren't portable across machine / Xcode / simulator
   (anti-aliasing, font rendering), so `ci.yml` renders them locally only and **skips** them on the
   runner. Nothing automated checks the UI's visual *intent*.
2. **They can't judge intent.** A diff means "pixels changed," not "the result is wrong." Re-record a
   baseline that introduces truncation and pixel-diff happily reports "matches new baseline" — the
   semantic regression sails through.

We already run an **LLM-as-judge** over generated *code* (`/eval`: golden set + weighted rubric +
thresholds, advisory in CI). The question is whether to extend that judge to *pixels*.

## Options

| Option | What | Determinism | CI-portable | Verdict |
|---|---|---|---|---|
| **A — replace** pixel-diff with a VLM oracle as the test gate | LLM pass/fail instead of byte compare | ❌ flaky (verdict varies run-to-run) | ✅ | **Rejected** — trades the suite's best property (reproducible gates) for semantic flexibility; injects non-determinism + per-image cost into a *correctness gate* |
| **B — add** an advisory VLM eval over the committed baselines | second judge; pixel-diff stays the gate | judge varies, but it's **advisory** (a human adjudicates) | ✅ (judges committed PNGs on `ubuntu`) | **Chosen** |
| **C — do nothing** | keep pixel-only, local-only | ✅ | n/a | Rejected — leaves both gaps open |

## Decision

Add a **`visual` eval suite** — a vision-model judge that scores the **committed snapshot PNGs**
(`LocalSakeShopSnapshotTests/__Snapshots__/`) against a per-view **intent** rubric
([`evals/rubric.visual.md`](../../evals/rubric.visual.md)), reusing the existing `evals/` machinery
(golden cases, `schema/result.schema.json`, `thresholds.json`, the telemetry log).

- **It complements, never replaces, pixel snapshots.** Pixel-diff stays the precise (local) regression
  check; the visual eval is the *semantic* check that **can** run in CI and survives intentional restyles
  without re-recording. Pixel-diff asks "did it change?"; the visual eval asks "is it right?" — over the
  **same** images, so there is no new render pipeline and the inputs stay deterministic.
- **It is advisory, not a hard gate** (v1). Like `claude-eval.yml`, the workflow is **dormant** until
  opted in (`vars.CLAUDE_CI == 'true'` + an Anthropic credential) and posts findings as a PR comment; it
  does **not** fail the build. VLM verdicts vary run-to-run, so they must never flake a merge. Promotion
  to a soft-gate is allowed only **after** the rubric is calibrated and judge variance is measured.
- **It reuses the inputs the snapshot tests already produce.** Judging committed baselines means the eval
  runs hermetically on `ubuntu` (no simulator) and doubles as a guard on the baselines themselves: a
  re-recorded baseline that introduces truncation now fails the intent rubric that pixel-diff waves through.

## Alternatives considered

- **VLM as the test oracle (Option A).** Rejected — see table. Non-deterministic correctness gates erode
  trust; this project's identity is "guarantees, not memory."
- **Render screens fresh in CI and judge those.** Deferred — needs the macOS runner + simulator and
  reintroduces the portability problem the committed-baseline approach avoids. Baseline-judging is the
  right v1 scope; fresh-render is the documented next step if richer state coverage is needed.
- **Fold visual judging into `/eval`.** Rejected for v1 — the image-attachment mechanics and the visual
  rubric are distinct enough that a sibling `/visual-eval` skill keeps `/eval`'s code-quality focus clean.
  Both emit the same `schema/result.schema.json`.

## Consequences

- **The CI visual-intent gap is closed portably** — by an advisory signal that *can* run on `ubuntu`,
  not by making the flaky pixel suite run remotely.
- **Calibration is the real deliverable, not the plumbing.** Before any `results/` baseline is recorded
  or the suite is considered for a gate, the rubric must (a) **fail** a deliberately-bad image (a
  truncated CJK row) on its blocker criterion and (b) return a **stable** verdict across repeated runs.
  An uncalibrated visual eval is worse than none.
- **Cost is bounded and opt-in:** dormant by default, path-filtered to UI / baseline / rubric changes,
  the judged image set is small. Run locally for the take-home; commit the `results/` JSON as evidence.
- **New pipeline surface only:** `/visual-eval` skill, `rubric.visual.md`, `golden/visual/*`, a `visual`
  threshold, and a dormant `claude-visual-eval.yml`. No production-code or app-target change.
