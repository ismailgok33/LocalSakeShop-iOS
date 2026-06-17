import SakeData
import Testing

/// Proves SakeData's bundled `shops.json` (read via `Bundle.module`) embeds in and resolves from the
/// app process: with a failing remote, the repository must fall through to the bundled source.
struct RepositoryFallbackTests {
    @Test
    func test_repository_remoteFailure_fallsBackToBundled_inAppContext() async throws {
        let repository = DefaultSakeShopRepository(
            remote: FailingShopDataSource(),
            bundled: BundledShopDataSource(),
            cache: ShopCache()
        )

        let shops = try await repository.shops()

        #expect(shops.count == 10)
    }
}
