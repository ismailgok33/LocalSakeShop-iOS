import SakeDomain

/// A source of mapped sake shops. Abstracts "where do shops come from" (remote, bundled, …) so the
/// repository's fallback policy can compose sources without knowing their transport. Public so the App
/// composition root can substitute sources when wiring `DefaultSakeShopRepository`.
public protocol ShopDataSource: Sendable {
    func load() async throws -> [SakeShop]
}
