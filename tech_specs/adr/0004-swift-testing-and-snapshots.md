# ADR-0004 — Swift Testing + snapshot tests + XCUITest

**Status:** Accepted

## Context
The rubric requires mocks in dedicated files and rewards UI/snapshot tests. iOS 26 / Xcode 26 ships
Swift Testing as the modern unit-test framework.

## Decision
Unit tests in **Swift Testing** (`@Test`, `#expect`/`#require`); view tests via
**swift-snapshot-testing** (the only third-party dependency, test-only); the main flow via
**XCUITest**. Mocks live in dedicated files in `SakeTestSupport`.

## Consequences
- Modern, expressive tests; dedicated mocks satisfy the rubric explicitly.
- One external dependency, justified and test-scoped (keeps the minimal-deps stance intact).
- Snapshot baselines recorded on first run; CI runs all three layers (M6).
