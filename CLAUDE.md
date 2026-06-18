# LocalSakeShop — Engineering Constitution

> This file governs **all** work in this repository — human and AI. It is the single source of
> truth for *how* we build. Product intent and architecture live in [`tech_specs/`](tech_specs/);
> this file is the *rules*. If a rule here conflicts with a request, follow the rule and say so.

LocalSakeShop is a native iOS (SwiftUI) app — a list + detail browser for local sake shops —
built through a documented, **spec-driven agentic pipeline** (see [The AI-DLC pipeline](#the-ai-dlc-pipeline)).
Toolchain: **Swift 6 (Xcode 16+) · deployment iOS 17 / macOS 14**, strict concurrency on. (Developed on
Xcode 26.5; supports the current OS + the two prior majors — ADR-0005.)

## Golden rules (non-negotiable)

1. **The dependency rule (inward-pointing).** Dependencies point inward toward the domain:
   `Features → SakeDomain ← SakeData`, `Features → DesignSystem`, `SakeData → Networking`,
   `App → everything`.
   - `SakeDomain` imports **neither SwiftUI nor URLSession nor any other module** — pure Swift only.
   - **No feature imports another feature.** Cross-feature needs go through `SakeDomain`.
   - Don't add a dependency that violates the arrows; boundaries are enforced by package structure.
2. **Spec-first (ADR-0006).** Any change to behavior, a public contract, or acceptance criteria
   **updates the relevant `tech_specs/` file in the same change**. Code never silently diverges
   from spec; new public API without a spec entry fails `/pre-commit-review`.
3. **One type per file.** One primary `struct`/`class`/`enum`/`protocol` per file; filename == type name.
4. **No force-unwrap, force-try, or implicitly-unwrapped optionals** in non-test code
   (`!`, `try!`, `as!`, `T!`). Use `guard let`/`if let`, typed `throws`, or `assertionFailure` with a
   safe fallback. Tests may use `#require`.
5. **No hardcoded user-facing strings or magic values.** User text → String Catalog
   (`Localizable.xcstrings`). Spacing/size/color/radius → DesignSystem tokens. No literal numbers in
   views beyond `0`/`1`.
6. **Constructor dependency injection.** Inject dependencies as protocols through initializers. No
   singletons or service-locators except the App-target composition root. ViewModels depend on
   domain *protocols*, never concrete data types.
7. **Swift 6 strict concurrency.** `@MainActor` on ViewModels and UI; `Sendable` across boundaries;
   no data races; no `@unchecked Sendable` without a written justification.

## Code quality

- **Naming:** intention-revealing; types `UpperCamelCase`, members `lowerCamelCase`; booleans read as
  assertions (`isLoading`, `hasWebsite`); no abbreviations.
- **No duplication.** Shared UI → `DesignSystem`; shared logic → `SakeDomain`.
- **Minimal surface area.** `public` only what a consumer needs; everything else `internal`/`private`.
- **Errors are values.** Map transport/decoding failures into a domain error taxonomy, then to a
  `UserFacingError` with a localized message + retry affordance. Never surface a raw `Error`.
- **Accessibility is a default, not a pass.** Every interactive element has a label; ratings read as
  "N out of 5 stars"; supports Dynamic Type to XXL without truncation; meets contrast. Japanese (CJK)
  text must never truncate.

## State & UI

- Each async screen drives a `ViewState`: `loading / loaded(...) / empty / error(UserFacingError)`,
  with a **loading**, **empty**, and **error + Retry** surface. No silent failure; no infinite spinner.
- Views are declarative and dumb; logic lives in `@Observable @MainActor` ViewModels.

## Testing

- **Swift Testing** (`import Testing`, `@Test`, `#expect`/`#require`) for unit tests.
- **Mocks live in dedicated files** in `SakeTestSupport` (e.g. `MockSakeShopRepository.swift`) — never
  inline in a test file. Fixtures are built from the **real** sample payload.
- Test behavior, not implementation; one reason to fail per test; name
  `test_subject_condition_expectation`.
- View snapshots via swift-snapshot-testing; the main flow via XCUITest.
- **Definition of done for a module = its spec's "done = these tests" list is green.**

## Git & PR workflow

- **Conventional Commits** (`feat:`, `fix:`, `test:`, `chore:`, `docs:`, `refactor:`).
- **One PR per milestone** (M0…M8).
- Enable local hooks once per clone: `git config core.hooksPath .githooks`.

### Review cadence (enforced, not optional)
Rules are requests; **hooks and CI are guarantees.** Each check runs at the cheapest boundary that can
enforce it, so "did the review run" is never a matter of memory:

| Check | When | Enforced by |
|---|---|---|
| format | every save | Claude `PostToolUse` hook |
| `swiftlint --strict` | every commit (staged Swift) | `.githooks/pre-commit` |
| **`/pre-commit-review`** | every commit that stages Swift | `.githooks/pre-commit` requires fresh evidence |
| **`/ios-review`** | before pushing a branch with Swift changes | `.githooks/pre-push` requires fresh evidence |
| build + test | every PR | CI (M6) |
| `/code-review` | every code PR | CI (M6) |
| `/security-review` | PRs touching networking / parsing / URL / ATS / WebView | CI, path-filtered (M6) |
| `/eval` | changes to `.claude/**`, `evals/**`, `CLAUDE.md`, or a model bump | CI, path-filtered (M6) |
| `/visual-eval` (advisory) | PRs touching UI or snapshot baselines | CI, path-filtered, **dormant** — never blocks (ADR-0009) |

Review evidence is content-addressed (staged-diff hash / HEAD sha) and auto-expires when the code
changes. Bypass a gate only with `--no-verify`, and say why.

## The AI-DLC pipeline

Govern → **Specify** (`tech_specs/`, human gate) → **Decompose** (module contracts) → **Construct**
(TDD per module) → **Verify** (`/eval` + reviews + CI) → **Document** (`/sync-readme`). Tooling lives
in `.claude/skills/`, `.claude/agents/`, `.claude/workflows/`, and golden evals in `evals/`. Specs are
authoritative; code is generated *from* them and kept coherent with them (rule 2). See
[`tech_specs/ai-dlc/prompt-strategy.md`](tech_specs/ai-dlc/prompt-strategy.md).

## Build & test commands

```bash
# Per package (fast inner loop)
swift test --package-path Modules/<Package>

# App: build + all tests on the booted simulator
xcodebuild test -scheme LocalSakeShop \
  -destination 'platform=iOS Simulator,name=iPhone 17'

# Quality gates
swiftformat . && swiftlint --strict
```
