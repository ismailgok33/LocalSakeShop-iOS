# Prompt Strategy — version-controlled, parametric, reproducible

This project treats prompts as **source code**. Every skill (`.claude/skills/*/SKILL.md`) and subagent
(`.claude/agents/*.md`) is a version-controlled prompt template — diffable, reviewable, and revertible
like any other code. This document is the contract for how we write and evolve them.

## Principles

1. **Version-controlled templates.** No ad-hoc prompting for pipeline work; the template lives in the
   repo and changes go through PR + `/eval` (regression check) before they ship.
2. **Parametric input injection.** Templates take input via `$ARGUMENTS` (and `$1`, `$2`) — the only
   variable surface. No hidden state; the same arguments produce the same behaviour.
3. **System / user role separation.** Durable persona + rules live in the subagent's system prompt
   (`.claude/agents/*`); the per-invocation task is the user message (the skill body + `$ARGUMENTS`).
   We never smuggle task specifics into the persona, nor persona into the task.
4. **Single source of truth → no context drift.** Prompts reference `tech_specs/` and `CLAUDE.md`
   rather than restating rules inline, so when a rule changes there is exactly one place to change it.
5. **Typed I/O contracts.** Every skill declares an Input / Output / Errors contract; structured
   outputs use JSON Schemas (see the Workflow's `VERDICT_SCHEMA` and the `validate_shop_payload` MCP
   tool) so an agent never has to interpret ambiguous text.

## Lifecycle

```
author/edit template → /eval (golden cases + LLM-as-judge) → review score delta in PR → merge
                                                                      ↓
                          telemetry (per run: task, model, tokens, pass/fail, retries) → /sync-readme
```

## Testability

Because templates are parametric and reference fixed specs, a prompt change is reproducible and
measurable: the same golden inputs yield comparable scores, so regressions are caught **before merge**
rather than discovered in output. This is what lets us change models or prompts with confidence.
