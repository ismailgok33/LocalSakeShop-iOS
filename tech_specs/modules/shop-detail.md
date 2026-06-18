# Module: ShopDetailFeature

**Layer:** Presentation. **Depends on:** SakeDomain, DesignSystem.

## Public surface
- `@Observable @MainActor final class ShopDetailViewModel` —
  `init(shop: SakeShop, mapsOpener: any MapsOpening, webOpener: any WebOpening)`; exposes display values
  `name`, `description`, `address`, `rating`, `pictureURL: URL?`, `hasWebsite: Bool`, plus
  `func openAddress()`, `func openWebsite()`.
- `protocol MapsOpening: Sendable` — `func open(coordinate: Coordinate, name: String, fallbackURL: URL)`.
- `protocol WebOpening: Sendable` — `func open(_ url: URL)`.
  Both are injected side-effects (so opening is testable) and **owned by this feature**. Their concrete
  MapKit / SafariServices implementations are the App's job (M5); this feature imports neither MapKit nor
  SafariServices nor UIKit.
- `struct ShopDetailView: View` — `init(viewModel: ShopDetailViewModel)`; renders name, `RemoteImageView`
  (passing a "Photo of {name}" `contentDescription` for the loaded-image VoiceOver label),
  description, `StarRatingView`, `AddressLink`, `WebsiteButton` (shown only when `hasWebsite`). Scrolls so
  long CJK text / Dynamic Type XXL never truncate.

## Behavior
- `openAddress()`: hand the `coordinate` + `name` + `googleMapsURL` (fallback) to `mapsOpener`. The App's
  impl builds a native map item from the coordinate and falls back to `googleMapsURL` in the browser.
- `openWebsite()`: open `websiteURL` via `webOpener` (the App's impl uses an in-app Safari tab, falling
  back to the default browser). No-op when the shop has no website; the view also hides the button then.
- Image states are handled by DesignSystem's `RemoteImageView`: a **nil** picture → a calm "No photo"
  empty state (R2.4), while a present `pictureURL` that 404s/errors → a **retryable** failed state
  (tap-to-retry + one auto-retry, R2.6). The hero supplies a "Photo of {name}" accessibility description
  for the loaded case; the empty and failed states are self-describing (so VoiceOver never says
  "Photo of {name}" when there is no photo).

## done = these tests
- `test_detail_rendersAllFields` (snapshot) — **deferred to M6** (same decision as DesignSystem: iOS pixel
  baselines on the simulator once CI exists). The VM's display-value exposure is asserted now in the fast
  `swift test` loop, and a `#Preview` per state (all-fields / nil-picture+no-website) ships now.
- `test_detail_nilPicture_showsPlaceholder` — VM asserts `pictureURL == nil` now (drives the placeholder);
  the pixel placeholder is verified with the M6 snapshot suite.
- R2.6 failed/retry — covered by DesignSystem's `ImageLoadPhaseTests`
  (`test_resolvedPhase_persistentFailure_returnsFailed`,
  `test_resolvedPhase_freshAttemptAfterFailure_reattemptsAndRecovers`) for the decision + re-attempt
  logic; the failed-state *UI* (Retry affordance) is appearance-driven and simulator-only (ADR-0004),
  sharing the empty state's snapshot-verified placeholder structure.
- `test_openAddress_buildsMapItemFromCoordinates` (asserts coordinate + name passed to `mapsOpener`)
- `test_openAddress_fallsBackToGoogleMapsURL` (asserts `googleMapsURL` passed as the fallback)
- `test_openWebsite_opensSafariTab` (asserts `websiteURL` passed to `webOpener` when present)
- `test_openWebsite_absentWebsite_disablesButton` (asserts `hasWebsite == false` + `openWebsite()` is a
  no-op when absent)

## Test doubles (local — `Tests/ShopDetailFeatureTests/Doubles/`)
- `SpyMapsOpener`, `SpyWebOpener` capturing calls / URLs. Kept **local** to this feature's test target
  (not in `SakeTestSupport`) because `MapsOpening`/`WebOpening` are owned here, so the shared package can't
  see them; each is its own file (not inline in a test).
