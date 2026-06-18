# Module: ShopListFeature

**Layer:** Presentation. **Depends on:** SakeDomain, DesignSystem. (Not SakeData; not another feature.)

## Public surface
- `@Observable @MainActor final class ShopListViewModel` —
  `init(getSakeShops: GetSakeShops)`; `private(set) var state: ViewState<[SakeShop]>`;
  `var searchText: String`; `var sortOrder: ShopSortOrder`; `var visibleShops: [SakeShop]` (the loaded
  shops filtered by `searchText` then ordered by `sortOrder`); `func load() async`; `func refresh() async`;
  `func retry() async`.
- `enum ShopSortOrder` (`default` / `ratingHighToLow` / `nameAscending`; `CaseIterable`) — the sort options.
- `struct ShopListView: View` — `init(viewModel: ShopListViewModel, onSelect: @escaping (SakeShop) -> Void)`;
  `.searchable` bound to `searchText`, a sort `Menu` bound to `sortOrder`.

## Behavior
- `load()`: set `.loading` → call the use case → `.loaded(shops)` / `.empty` (zero shops) /
  `.error(UserFacingError)`. `refresh()` (pull-to-refresh, R1.7) runs the same fetch **without** flipping
  to `.loading`, so the current list stays visible under the system refresh indicator. The `.loading`
  state renders a `ShopListSkeleton` (redacted placeholder rows), not a bare spinner.
- Each row shows name + address + a `RatingBadge` and a disclosure chevron (via DesignSystem's
  `ShopRowView`). Tapping a row calls `onSelect(shop)`; navigation is owned by the App composition root.
- Search/sort (R1.8/R1.9): `searchText` filters `visibleShops` by name OR address (case- + diacritic-
  insensitive, CJK/romaji-safe); `sortOrder` orders them (rating high→low or name A–Z; default = original
  order; rating ties broken by name for determinism). The view renders `visibleShops` in the `.loaded`
  case, or a `ContentUnavailableView.search` "no results" surface when a query matches nothing. The use
  case (`GetSakeShops`) stays unchanged — search/sort is **presentation state owned by the VM** (the
  domain's filtering seam is reserved for a future domain-level query).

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
- `test_shopListViewModel_search_filtersByNameAndAddress`, `test_shopListViewModel_search_caseAndDiacriticInsensitive`,
  `test_shopListViewModel_search_noMatch_isEmpty`, `test_shopListViewModel_sort_byRatingHighToLow`,
  `test_shopListViewModel_sort_byName` — search/sort filter+order logic (R1.8/R1.9)
- `test_shopList_rendersNameAddressRating` (snapshot) — **deferred to M6** (same decision as DesignSystem:
  iOS-accurate pixel baselines, default + Dynamic Type XXL / light+dark, run on the simulator once CI
  exists). VM logic above runs now in the fast `swift test` loop; a `#Preview` per state ships now.
- `test_shopList_tapRow_invokesOnSelect` — **deferred to M6** (reliably exercising a `List` row tap needs
  the simulator host / XCUITest; the `onSelect` wiring is covered by the App's main-flow UI test in M5).

## Mocks (SakeTestSupport)
- `MockSakeShopRepository` injected into a real `GetSakeShops`.
