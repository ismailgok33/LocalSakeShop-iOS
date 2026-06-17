# ADR-0007 — XcodeGen project generation

**Status:** Accepted (M5)

## Context
A reviewer must be able to unzip → open in Xcode → Run with zero setup tooling, which requires a real
`.xcodeproj`. But a hand-maintained `.pbxproj` is fragile, merge-hostile, and drifts from the actual
`Modules/` SPM packages — which are the source of truth ([ADR-0003](0003-multi-package-spm.md)). The
dev path also contains a space (`iOS Projects`), so the project must reference the seven local packages
robustly. We want the project description to be human-readable, diffable, and regenerable.

## Decision
Use **XcodeGen**. `project.yml` is the source of truth; we commit **both** `project.yml` **and** the
generated `LocalSakeShop.xcodeproj`. Reviewers open the committed `.xcodeproj` directly; contributors
install xcodegen (`brew install xcodegen`) and run `xcodegen generate` after structural changes.

The project wires the seven local packages, targets **iOS 17** ([ADR-0005](0005-deployment-target.md)),
Swift 6 strict concurrency, bundle id `com.bimm.LocalSakeShop`, and a single shared `LocalSakeShop`
scheme (app + unit-test targets). The synthesized Info.plist ships **no `NSAppTransportSecurity` key** —
ATS stays secure by default, coherent with [ADR-0002](0002-remote-plus-offline-fallback.md) and
[`02-data-contract.md`](../02-data-contract.md) (no global ATS disable).

## Alternatives rejected
1. **Hand-edited `.pbxproj`** — fragile, unreadable diffs, frequent merge conflicts, and silent drift
   from the package graph; the very failure mode ADR-0003 flagged for M5.
2. **Tuist** — heavier: adds a runtime/dependency and a manifest-compile step for a project this size.
   XcodeGen's declarative YAML is sufficient.
3. **Pure SwiftPM executable / no app target** — not possible: an iOS app needs an app target with an
   Info.plist, asset catalog, and launch configuration that SwiftPM cannot express.

## Consequences
- Committing a generated artifact is a deliberate trade (reviewer convenience > "never commit generated
  files"). We mitigate drift by keeping `project.yml` authoritative and documenting the
  `xcodegen generate` regenerate command in [`modules/app.md`](../modules/app.md) (and in the README at
  the Document phase, M8).
- New files added under a globbed source directory require a `xcodegen generate` to appear in the
  project.
- This is the project's **first `.xcodeproj` ↔ SPM integration point**; the contract for that wiring
  lives in [`modules/app.md`](../modules/app.md).
