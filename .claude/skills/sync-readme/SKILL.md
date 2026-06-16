---
name: sync-readme
description: Regenerate the README from tech_specs and git history — overview, setup, architecture diagram, decisions/ADR index, testing, accessibility, the structured AI-usage telemetry table, evals results, coverage matrix, and the "what I'd do next" roadmap. Use during the Document phase or before submission.
---

# /sync-readme — regenerate the README from sources of truth

Operates the **Document** phase. The README is generated, not hand-maintained, so it never drifts.

## I/O contract
- **Input:** `$ARGUMENTS` = optional section to refresh; defaults to the whole README.
- **Output:** an updated `README.md` whose claims are all backed by `tech_specs/`, `.claude/`,
  `evals/`, or git history. Flags any section it could not source.
- **Errors:** never invent results (test counts, eval scores). If a number isn't measurable, say so.

## Sections
1. Overview + screenshots/GIF.
2. Setup & dependencies (incl. `git config core.hooksPath .githooks`; simulator = iPhone 17).
3. Architecture — module graph (Mermaid) + the dependency rule, sourced from `01-architecture.md`.
4. Decisions — index of `tech_specs/adr/*`, one-line rationale each.
5. Testing — coverage matrix mapping grading criteria → tests.
6. Accessibility — what was audited and the result.
7. **AI usage** (the showcase) — pipeline overview, the prompt strategy, the **structured telemetry
   table** (per agent: task, model, tokens, pass/fail, retries) + success-rate SLO, evals results,
   the MCP catalog, and the team-adoption guide.
8. What I'd do next — the roadmap.

## Done when
Every claim is traceable to a committed source, and the AI-usage section tells the pipeline story.
