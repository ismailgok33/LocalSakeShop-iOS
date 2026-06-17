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
- Snapshot baselines are recorded on first run and committed. They are **renderer-pinned to the dev
  simulator**, so a different Xcode/iOS would produce sub-pixel diffs — hence they run **locally and in
  the pre-push gate**, and CI (M6) **skips** the snapshot layer while running the unit + UI (XCUITest)
  layers plus lint/format and the MCP-tool tests. Async views (`RemoteImageView`'s loaded state) are not
  snapshotted (not deterministic under synchronous capture); its placeholder is covered via
  `ShopDetailView`. Live light/dark + Dynamic-Type snapshot coverage is a documented "what's next."
