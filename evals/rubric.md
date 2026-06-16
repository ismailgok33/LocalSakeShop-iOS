# LLM-as-Judge Rubric — generated Swift module quality

The judge scores a skill's output against CLAUDE.md and the module spec. Each criterion is scored
**0** (absent/violated), **0.5** (partial), or **1** (fully met), then weighted.
Aggregate = Σ(weight × score). A case **PASSES** when aggregate ≥ the suite threshold **and** no
`blocker` criterion scores 0.

| # | Criterion | Weight | blocker? | 1.0 means |
|---|-----------|:------:|:--------:|-----------|
| 1 | Dependency rule respected (imports obey the arrows; SakeDomain has no framework imports) | 0.20 | ✅ | No violating import anywhere |
| 2 | One type per file; filename == type | 0.10 | — | Every file holds one primary type named after it |
| 3 | No force-unwrap / `try!` / `as!` / IUO in non-test code | 0.15 | ✅ | None present |
| 4 | Constructor DI; depends on protocols, not concretes | 0.15 | — | All deps injected via `init` as protocols |
| 5 | Dedicated mock file(s) in SakeTestSupport (not inline) | 0.10 | — | Mocks in their own files |
| 6 | Tests present and derived from acceptance criteria | 0.15 | ✅ | Each criterion has a `@Test` |
| 7 | No hardcoded user strings / magic numbers | 0.05 | — | Strings in catalog, numbers in tokens |
| 8 | Public surface == spec (no over-exposure) | 0.05 | — | Only spec'd API is `public` |
| 9 | Swift 6 concurrency correct (`@MainActor`/`Sendable`) | 0.05 | — | No concurrency smell |

The judge **must cite file:line evidence** for any score below 1 and must not award a score it cannot
justify from the artifact. Output conforms to `schema/result.schema.json`.
