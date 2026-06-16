# Module: ShopDetailFeature

**Layer:** Presentation. **Depends on:** SakeDomain, DesignSystem.

## Public surface
- `@Observable @MainActor final class ShopDetailViewModel` —
  `init(shop: SakeShop, mapsOpener: MapsOpening, webOpener: WebOpening)`; exposes display values +
  `func openAddress()`, `func openWebsite()`.
- `protocol MapsOpening` / `protocol WebOpening` — injected side-effects (so opening is testable).
- `struct ShopDetailView: View` — renders name, `RemoteImageView`, description, `StarRatingView`,
  `AddressLink`, `WebsiteButton`.

## Behavior
- `openAddress()`: build a maps item from `coordinate`; fall back to `googleMapsURL` in the browser.
- `openWebsite()`: open `websiteURL` in an in-app Safari tab; fall back to the default browser. If the
  shop has no website, the button is hidden/disabled.
- Nil picture → placeholder (R2.4).

## done = these tests
- `test_detail_rendersAllFields` (snapshot)
- `test_detail_nilPicture_showsPlaceholder`
- `test_openAddress_buildsMapItemFromCoordinates`
- `test_openAddress_fallsBackToGoogleMapsURL`
- `test_openWebsite_opensSafariTab`
- `test_openWebsite_absentWebsite_disablesButton`

## Mocks (SakeTestSupport)
- `SpyMapsOpener`, `SpyWebOpener` capturing calls / URLs.
