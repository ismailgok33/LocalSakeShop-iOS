import SakeDomain

/// In-memory cache of the last successful `[SakeShop]`. An `actor` so concurrent reads/writes from the
/// repository are serialized without locks. The cache is intentionally process-lifetime only — it warms
/// the UI on a transient remote failure; it is not a persistence layer.
public actor ShopCache {
    private var cachedShops: [SakeShop]?

    public init(cachedShops: [SakeShop]? = nil) {
        self.cachedShops = cachedShops
    }

    /// The last stored shops, or `nil` if nothing has been cached yet.
    public func load() -> [SakeShop]? {
        cachedShops
    }

    /// Replaces the cached shops with the latest successful fetch.
    public func save(_ shops: [SakeShop]) {
        cachedShops = shops
    }
}
