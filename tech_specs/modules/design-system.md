# Module: DesignSystem

**Layer:** Design. **Depends on:** SwiftUI only. Sake-agnostic — no domain types.

## Public surface
- **Tokens:** `Spacing`, `Typography`, `SemanticColor`, `Radius` — no magic number escapes this module.
- **Components:**
  - `StarRatingView(rating: Double)` — partial stars; combined VoiceOver label "N out of 5 stars".
  - `RemoteImageView(url: URL?)` — placeholder / error / nil states; caching; cancellation; handles
    `.webp` and `http→https`.
  - `ShopRowView`, `RatingBadge`, `AddressLink`, `WebsiteButton`.
  - `LoadingView`, `ErrorStateView(retry:)`, `EmptyStateView`.

## Behavior
- Components are stateless where possible and Dynamic-Type + CJK safe (no truncation).
- `RemoteImageView` takes an injectable image loader so snapshots are deterministic.

## done = these tests (snapshots + unit)
- `test_starRating_partialStars_rendering` (snapshot)
- `test_starRating_accessibilityLabel`
- `test_remoteImage_nilUrl_showsPlaceholder`
- `test_errorStateView_retry_invokesCallback`
- `test_shopRow_snapshot_defaultAndXXL` (snapshots at default + accessibility XXL)

## Mocks (SakeTestSupport)
- `StubImageLoader` for deterministic `RemoteImageView` snapshots.
