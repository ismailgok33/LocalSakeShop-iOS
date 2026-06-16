# ADR-0005 — Deployment target iOS 26

**Status:** Accepted

## Context
The newest SwiftUI, Observation (`@Observable`), and Swift Testing are cleanest on iOS 26. Production
apps usually target N-1/N-2 for device reach.

## Decision
Target iOS 26 for this assignment to showcase current best practice (Observation, strict concurrency,
Swift Testing) without back-deployment shims.

## Consequences
- Cleanest modern code for the reviewer.
- Acknowledged tradeoff: a production app would lower the target for device reach; the architecture is
  independent of the choice, so lowering it later is mechanical.
