# Module: ShopListFeature

**Layer:** Presentation. **Depends on:** SakeDomain, DesignSystem. (Not SakeData; not another feature.)

## Public surface
- `@Observable @MainActor final class ShopListViewModel` —
  `init(getSakeShops: GetSakeShops)`; `private(set) var state: ViewState<[SakeShop]>`;
  `func load() async`; `func retry() async`.
- `struct ShopListView: View` — `init(viewModel: ShopListViewModel, onSelect: @escaping (SakeShop) -> Void)`.

## Behavior
- `load()`: set `.loading` → call the use case → `.loaded(shops)` / `.empty` (zero shops) /
  `.error(UserFacingError)`.
- Each row shows name + address + `StarRatingView`. Tapping a row calls `onSelect(shop)`; navigation is
  owned by the App composition root, not the feature.

## done = these tests
- `test_shopListViewModel_loadSuccess_setsLoaded`
- `test_shopListViewModel_loadEmpty_setsEmpty`
- `test_shopListViewModel_loadFailure_setsError`
- `test_shopListViewModel_retry_reloads`
- `test_shopList_rendersNameAddressRating` (snapshot)
- `test_shopList_tapRow_invokesOnSelect`

## Mocks (SakeTestSupport)
- `MockSakeShopRepository` injected into a real `GetSakeShops`.
