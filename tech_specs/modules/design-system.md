# Module: DesignSystem

**Layer:** Design. **Depends on:** SwiftUI only (plus one guarded `UIKit`/`AppKit` section for image
decoding). Sake-agnostic and platform-agnostic — no domain types, no MapKit/SafariServices.

## Layout
Sources are grouped by role: `Tokens/` (spacing, typography, color, radius), `Components/` (reusable
views + the image-loading abstraction), `States/` (loading / empty / error surfaces, mirroring the
`ViewState` enum). Subfolders are **navigational only** — SPM compiles all of `Sources/` as one module;
the structural boundary is the package itself. (Atomic design's organism tier lives in the feature
packages, not here, so a role-based split fits better than Atoms/Molecules/Organisms.)

## Public surface
- **Tokens:** `Spacing`, `Typography`, `SemanticColor`, `Radius` — no magic number escapes this module.
  The full scales are public API for consumers (features wire them in M4); not every value is consumed
  internally yet.
- **State:** `ViewState<Value>` (`loading`/`loaded`/`empty`/`error`) + `UserFacingError` (localized
  message + `isRetryable`) — sake-agnostic; feature ViewModels map `SakeError` → `UserFacingError`.
- **Components:**
  - `StarRatingView(rating:outOf:)` — partial stars + a combined VoiceOver label "N out of 5 stars".
    The math/label live in the testable `StarRating` enum.
  - `RemoteImageView(url:loader:)` — placeholder / loading / failure / nil states; the `ImageLoading`
    loader is injectable (default `URLSessionImageLoader`). Handles `.webp` and arbitrary hosts via the
    platform decoder. (URL `http→https` upgrade happens upstream in SakeData's mapper, not here.)
    **Fills the consumer-set frame and center-crops the overflow** (aspect-fill + rounded corners), so a
    fixed-height frame yields a uniform image box regardless of the source image's aspect ratio.
  - `ShopRowView(title:subtitle:rating:)` — domain-agnostic row (primitives, not entities).
  - `RatingBadge(rating:)`.
  - `AddressLink(address:action:)`, `WebsiteButton(action:)` — styled controls; the Maps/Safari open
    behaviour is injected by the app (the detail feature owns `MapsOpening`/`WebOpening`).
  - `LoadingView`, `ErrorStateView(message:retry:)`, `EmptyStateView(message:)`.

## Behavior
- Components are stateless where possible and Dynamic-Type + CJK safe (`Text` wraps, no truncation).
- `RemoteImageView`'s synchronous `url == nil` placeholder branch makes the *placeholder* deterministic
  for snapshots; the async *loaded* state isn't snapshot-deterministic (ADR-0004 — the appearance-driven
  load can't settle under synchronous capture), so its fill/center-crop is verified on the simulator.
- User-facing literals are `LocalizedStringKey`s (catalog-ready); the JA String Catalog lands in M7.

## done = these tests
- `test_fills_partialRating_distributesAcrossStars`, `test_fills_clampsOutOfRange`,
  `test_accessibilityLabel_wholeAndFractional` — pure `StarRating` logic, run on macOS via `swift test`.
- **Snapshot tests deferred to M6** (ADR-0004 + the "option 1" build decision): iOS-accurate pixel
  baselines for the views (default + Dynamic Type XXL, light/dark) run on the simulator once CI exists.
  The module is built cross-platform so logic + compile are verified now in the fast `swift test` loop.

## Test double
- No loader stub is used: snapshots drive `RemoteImageView` through its synchronous `nil`-picture
  placeholder (deterministic), and the async loaded/cropped hero is verified on the simulator — the
  appearance-driven load can't settle under synchronous capture (ADR-0004). (A stubbed `ImageLoading`
  was prototyped for a loaded-state baseline and dropped for this reason.)
