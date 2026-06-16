# ADR-0006 — Spec-driven development model & spec↔code coherence

**Status:** Accepted

## Context
The pipeline generates code from specs. Pure "specs-only, code is disposable, regenerate everything"
SDD is brittle for real SPM/Xcode/snapshot artifacts; ad-hoc prompting drifts from intent.

## Decision
**Spec-anchored** SDD: `tech_specs/` is the source of truth for intent, public contracts, and
acceptance tests. Code is generated from specs, but bounded code-level iteration (TDD loops, agent
self-correction) is allowed. Any change to behavior, a public contract, or acceptance criteria updates
the spec **in the same change** (spec-first), enforced by `/pre-commit-review` + evals.

## Consequences
- Specs stay authoritative without the fragility of full regeneration.
- Coherence is enforced mechanically — a new public API without a spec entry fails the gate.
- A defensible, senior position on AI-assisted development, and an interview talking point.
