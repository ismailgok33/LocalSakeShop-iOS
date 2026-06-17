---
name: ios-review
description: Adversarial iOS code review of the current diff against CLAUDE.md and tech_specs — architecture/dependency-rule conformance, Swift 6 concurrency, accessibility, naming, no hardcoded values, and spec↔code coherence. Use before committing a module or opening a PR.
---

# /ios-review — adversarial review vs the constitution

Operates the **Verify** phase. Be skeptical; assume there are violations and find them.

## I/O contract
- **Input:** `$ARGUMENTS` = optional scope (a module name or "diff"); defaults to the working-tree diff.
- **Output:** a findings list — each with severity (blocker/major/minor), file:line, the CLAUDE.md
  rule or spec clause violated, and a concrete fix. End with a single PASS/FAIL verdict.
- **Errors:** never rubber-stamp. If you cannot verify a claim, mark it "unverified" — don't pass it.

## Checklist
- **Dependency rule:** any import that violates the arrows? Does SakeDomain import SwiftUI/URLSession?
  Does a feature import another feature?
- **Spec coherence (rule 2):** is new/changed public API reflected in `tech_specs/`?
- **Concurrency:** `@MainActor` correctness, `Sendable`, no data races, no `@unchecked` without reason.
- **Safety:** no force-unwrap / try! / as! / IUO in non-test code.
- **No hardcoding:** user strings in the String Catalog; magic numbers in DesignSystem tokens.
- **Accessibility:** labels present; rating reads "N out of 5 stars"; Dynamic Type; CJK no-truncation.
- **Testing:** acceptance criteria covered; mocks in dedicated files.
- **Naming / one-type-per-file / duplication.**

## Record evidence (this unlocks the push gate)
On a PASS, record it so `.githooks/pre-push` will allow the push:
```
bash .githooks/record-review.sh ios-review PASS "<one-line summary>"
```
The evidence is keyed to HEAD, so a new commit invalidates it — re-review after fixes.

## Done when
Every checklist item is judged with file:line evidence, a single PASS/FAIL verdict is given, **and** a
PASS is recorded.
