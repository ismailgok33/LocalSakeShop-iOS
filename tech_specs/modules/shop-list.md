# Module: ShopListFeature

**Layer:** Presentation. **Depends on:** SakeDomain, DesignSystem. (Not SakeData; not another feature.)

## Public surface
- `@Observable @MainActor final class ShopListViewModel` —
  `init(getSakeShops: GetSakeShops)`; `private(set) var state: ViewState<[SakeShop]>`;
  `func load() async`; `func refresh() async`; `func retry() async`.
- `struct ShopListView: View` — `init(viewModel: ShopListViewModel, onSelect: @escaping (SakeShop) -> Void)`.

## Behavior
- `load()`: set `.loading` → call the use case → `.loaded(shops)` / `.empty` (zero shops) /
  `.error(UserFacingError)`. `refresh()` (pull-to-refresh, R1.7) runs the same fetch **without** flipping
  to `.loading`, so the current list stays visible under the system refresh indicator. The `.loading`
  state renders a `ShopListSkeleton` (redacted placeholder rows), not a bare spinner.
- Each row shows name + address + a `RatingBadge` and a disclosure chevron (via DesignSystem's
  `ShopRowView`). Tapping a row calls `onSelect(shop)`; navigation is owned by the App composition root.

### `SakeError` → `UserFacingError` mapping (owned here)
The feature is the only layer that knows both the domain error taxonomy and the UI error model, so the
mapping lives in `UserFacingError+SakeError.swift`. Messages use `String(localized:)` (catalog-ready;
the JA catalog lands in M7). All cases are `isRetryable: true` (re-loading the list is always safe):
`.offline` → "No internet connection", `.server` → "The server had a problem",
`.decoding` → "Couldn't load the shops", `.unknown` → "Something went wrong". Non-`SakeError` throws map
to the `.unknown` message so no raw error reaches the UI.

## done = these tests
- `test_shopListViewModel_loadSuccess_setsLoaded`
- `test_shopListViewModel_loadEmpty_setsEmpty`
- `test_shopListViewModel_loadFailure_setsError`
- `test_shopListViewModel_retry_reloads`
- `test_shopListViewModel_refresh_refetchesAndSetsLoaded`
- `test_shopList_rendersNameAddressRating` (snapshot) — **deferred to M6** (same decision as DesignSystem:
  iOS-accurate pixel baselines, default + Dynamic Type XXL / light+dark, run on the simulator once CI
  exists). VM logic above runs now in the fast `swift test` loop; a `#Preview` per state ships now.
- `test_shopList_tapRow_invokesOnSelect` — **deferred to M6** (reliably exercising a `List` row tap needs
  the simulator host / XCUITest; the `onSelect` wiring is covered by the App's main-flow UI test in M5).

## Mocks (SakeTestSupport)
- `MockSakeShopRepository` injected into a real `GetSakeShops`.
