# ADR-0005 — Deployment target: iOS 17 (current − 2)

**Status:** Accepted (supersedes the earlier iOS 26 stance)

## Context
The newest SwiftUI, Observation (`@Observable`), and Swift Testing are attractive for showcasing
current practice, but pinning the deployment target to the newest OS (iOS 26) forces a reviewer onto
Xcode 26.5 — bleeding edge — just to open and run the project. For a take-home graded partly on "can
they run it," that reach cost outweighs the version-number flex.

## Decision
Target **iOS 17 / macOS 14** — the standard large-app rule of thumb of "the current major and the two
prior" (N-2). Apple's year-based renaming means the three latest majors are iOS 26 → 18 → **17**, so
N-2 is iOS 17. Build/test with the **Xcode 16+** toolchain (Swift 6); developed on Xcode 26.5.

iOS 17 is also the exact floor that retains everything being showcased: `@Observable` is iOS 17, while
Swift Testing + Swift 6 strict concurrency come from the toolchain (Xcode 16+), independent of the
deployment target. So N-2 costs nothing in modern API.

## Consequences
- Runs on iOS 17 / 18 / 26 simulators and builds on Xcode 16 or newer — a far wider reviewer base than
  Xcode-26.5-only.
- Verified: every package builds for macOS 14 (`swift test`, all green) and the SwiftUI packages build
  for the iOS 17 simulator (`xcodebuild`) — no newer API leaked in.
- `swift-tools-version` lowered 6.2 → 6.0 (the only thing requiring 6.2 was `.iOS(.v26)`); Swift 6
  language mode + strict concurrency remain the default.
- This is the N-1/N-2 production-reach stance the original ADR already anticipated.
