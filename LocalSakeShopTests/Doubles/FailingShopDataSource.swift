import SakeData
import SakeDomain

/// A `ShopDataSource` that always fails — forces ``DefaultSakeShopRepository`` onto its fallback path
/// so the App test can prove the bundled source resolves inside the app process.
struct FailingShopDataSource: ShopDataSource {
    struct LoadFailure: Error {}

    func load() async throws -> [SakeShop] {
        throw LoadFailure()
    }
}
