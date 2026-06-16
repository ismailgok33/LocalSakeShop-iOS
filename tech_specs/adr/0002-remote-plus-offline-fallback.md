# ADR-0002 — Remote fetch + bundled offline fallback

**Status:** Accepted

## Context
The data is supplied as a static JSON file, yet the rubric explicitly grades "a proper networking
layer" with "error handling with actual user-facing feedback." A purely-bundled read would not
exercise networking.

## Decision
Host the JSON and fetch it over HTTPS through the `Networking` package; cache successful responses; on
failure fall back to the most recent cache, then to the bundled copy. Surface failures as a
`UserFacingError` with a Retry action.

## Consequences
- Satisfies the networking + error-handling criteria honestly while honoring the supplied data.
- Enables a genuine offline story and a real error/Retry surface to demonstrate.
- Slightly more code (data sources + repository policy) — covered by TDD in `SakeData` with
  `URLProtocol` stubs.
