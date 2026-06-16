# ADR-0003 — Multi-package SPM modular architecture

**Status:** Accepted

## Context
The brief grades "Modular Architecture", "Clean Architecture", and re-usability for a different API.
Options: folder groups in one target, one local package, or several local packages.

## Decision
Several local Swift packages under `Modules/`, integrated via local path references, with the app
target as a thin composition root.

## Consequences
- The dependency rule becomes **structural**: a violating import fails to compile, not just review.
- Fast, isolated `swift test` per package; clear ownership boundaries; `/scaffold-module` demonstrates
  re-usability for a different API/data source.
- Cost: wiring local packages into the `.xcodeproj` — addressed at M5 (XcodeGen/Tuist or careful
  `pbxproj`).
