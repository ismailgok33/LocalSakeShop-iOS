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
  - `ShopRowView(title:subtitle:rating:)` — domain-agnostic row (primitives, not entities).
  - `RatingBadge(rating:)`.
  - `AddressLink(address:action:)`, `WebsiteButton(action:)` — styled controls; the Maps/Safari open
    behaviour is injected by the app (the detail feature owns `MapsOpening`/`WebOpening`).
  - `LoadingView`, `ErrorStateView(message:retry:)`, `EmptyStateView(message:)`.

## Behavior
- Components are stateless where possible and Dynamic-Type + CJK safe (`Text` wraps, no truncation).
- `RemoteImageView`'s injectable `ImageLoading` makes snapshots deterministic.
- User-facing literals are `LocalizedStringKey`s (catalog-ready); the JA String Catalog lands in M7.

## done = these tests
- `test_fills_partialRating_distributesAcrossStars`, `test_fills_clampsOutOfRange`,
  `test_accessibilityLabel_wholeAndFractional` — pure `StarRating` logic, run on macOS via `swift test`.
- **Snapshot tests deferred to M6** (ADR-0004 + the "option 1" build decision): iOS-accurate pixel
  baselines for the views (default + Dynamic Type XXL, light/dark) run on the simulator once CI exists.
  The module is built cross-platform so logic + compile are verified now in the fast `swift test` loop.

## Test double
- `StubImageLoader` (a deterministic `ImageLoading`) — added with the M6 snapshot suite.
