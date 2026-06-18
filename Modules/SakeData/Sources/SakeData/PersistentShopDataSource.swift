import SakeDomain

/// A ``ShopDataSource`` that can also persist shops, so ``DefaultSakeShopRepository`` can write a
/// successful remote refresh back to local storage (Tier-1 stale-while-revalidate, ADR-0008).
/// Implemented by ``LocalShopDataSource``.
public protocol PersistentShopDataSource: ShopDataSource {
    func save(_ shops: [SakeShop]) async throws
}
