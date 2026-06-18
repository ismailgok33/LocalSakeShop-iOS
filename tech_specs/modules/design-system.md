# Module: DesignSystem

**Layer:** Design. **Depends on:** SwiftUI only (plus guarded `UIKit`/`AppKit` sections for image
decoding and the adaptive accent color). Sake-agnostic and platform-agnostic — no domain types, no
MapKit/SafariServices.

## Layout
Sources are grouped by role: `Tokens/` (spacing, typography, color, radius), `Components/` (reusable
views + the image-loading abstraction), `States/` (loading / empty / error surfaces, mirroring the
`ViewState` enum). Subfolders are **navigational only** — SPM compiles all of `Sources/` as one module;
the structural boundary is the package itself. (Atomic design's organism tier lives in the feature
packages, not here, so a role-based split fits better than Atoms/Molecules/Organisms.)

## Public surface
- **Tokens:** `Spacing`, `Typography`, `SemanticColor`, `Radius` — no magic number escapes this module.
  The full scales are public API for consumers (features wire them in M4); not every value is consumed
  internally yet. `SemanticColor.accent` is the warm sake-amber brand accent (applied app-wide as
  `.tint`); it is **adaptive** (deep amber in light, brighter gold in dark) so it meets WCAG AA contrast
  in both modes — a single fixed warm color can't.
- **State:** `ViewState<Value>` (`loading`/`loaded`/`empty`/`error`) + `UserFacingError` (localized
  message + `isRetryable`) — sake-agnostic; feature ViewModels map `SakeError` → `UserFacingError`.
- **Components:**
  - `StarRatingView(rating:outOf:)` — partial stars + a combined VoiceOver label "N out of 5 stars".
    The math/label live in the testable `StarRating` enum.
  - `RemoteImageView(url:contentDescription:loader:)` — four explicit states mirroring `ViewState`:
    **loading** (spinner) / **loaded** / **empty** (`url == nil` — an *expected absence*: a calm "No photo"
    placeholder, no action, R2.4) / **failed** (a present URL that 404s/errors — an *error*: a tappable
    **Retry** button, with one automatic retry after a short backoff for transient blips, R2.6). The
    `ImageLoading` loader is injectable (default `URLSessionImageLoader`); handles `.webp` and arbitrary
    hosts via the platform decoder. (URL `http→https` upgrade happens upstream in SakeData's mapper.)
    **Fills the consumer-set frame and center-crops the overflow** (aspect-fill + rounded corners), so a
    fixed-height frame yields a uniform box regardless of source aspect ratio. **Owns its accessibility
    per state:** the loaded image uses the injected `contentDescription` (e.g. "Photo of {shop}"), empty
    announces "No photo", failed announces as a retry button — so VoiceOver is never a misleading
    "Photo of X" when there is no photo.
  - `ShopRowView(title:subtitle:rating:)` — domain-agnostic row (primitives, not entities): leading
    title + subtitle, trailing `RatingBadge` + a decorative disclosure chevron (signals tap → detail).
  - `RatingBadge(rating:)` — compact "N ★" pill; shown on each list row for at-a-glance rating scanning.
  - `AddressLink(address:action:)`, `WebsiteButton(action:)` — styled controls (the website button is a
    prominent `.bordered` accent button); the Maps/Safari open behaviour is injected by the app (the
    detail feature owns `MapsOpening`/`WebOpening`).
  - `LoadingView`, `ErrorStateView(message:retry:)`, `EmptyStateView(message:)`.
  - `ShopListSkeleton(rowCount:)` — the list's loading state: redacted placeholder rows (a skeleton)
    instead of a bare spinner; collapses to a single "Loading" VoiceOver label.

## Behavior
- Components are stateless where possible and Dynamic-Type + CJK safe (`Text` wraps, no truncation).
- `RemoteImageView` derives **empty** synchronously from `url == nil`, so the "No photo" state is
  snapshot-deterministic; the **loaded** and **failed** states depend on the async appearance-driven load
  (ADR-0004 — can't settle under synchronous capture), so the fill/center-crop and the retry affordance
  are verified on the simulator. The load + auto-retry decision is extracted into the testable
  `resolvedPhase(url:loader:retryDelay:)`.
- User-facing literals are `LocalizedStringKey`s (catalog-ready); the JA String Catalog lands in M7.

## done = these tests
- `test_fills_partialRating_distributesAcrossStars`, `test_fills_clampsOutOfRange`,
  `test_accessibilityLabel_wholeAndFractional` — pure `StarRating` logic, run on macOS via `swift test`.
- `test_resolvedPhase_successfulLoad_returnsLoaded`, `test_resolvedPhase_persistentFailure_returnsFailed`,
  `test_resolvedPhase_transientFailureThenSuccess_recoversToLoaded` — pure image load/retry logic
  (`RemoteImageView.resolvedPhase`), macOS `swift test` with stubbed `ImageLoading`.
- A component snapshot of the **empty** "No photo" state (`url == nil`, deterministic); the loaded and
  failed states are simulator-verified (ADR-0004).
- `test_shopRowView_*` (row with `RatingBadge` + chevron; XXL stacks vertically, no truncation) and
  `test_shopListSkeleton_rendersRedactedRows` — DesignSystem component snapshots.
- **Snapshot tests deferred to M6** (ADR-0004 + the "option 1" build decision): iOS-accurate pixel
  baselines for the views (default + Dynamic Type XXL, light/dark) run on the simulator once CI exists.
  The module is built cross-platform so logic + compile are verified now in the fast `swift test` loop.

## Test double
- `ConstantImageLoader` / `RecoveringImageLoader` (dedicated `ImageLoading` stubs in `DesignSystemTests`)
  drive the `resolvedPhase` *unit* tests deterministically (load succeeds / always fails / fails-then-
  recovers). View-level **loaded** and **failed** *snapshots* remain infeasible (async appearance load,
  ADR-0004) and are simulator-verified; the **empty** state is snapshot-deterministic.
