import Foundation
import SakeData
import Testing

/// Proves SakeData's bundled `shops.json` (read via `Bundle.module`) embeds in and resolves from the app
/// process: with a failing remote and an empty local cache, the repository must seed from the bundled
/// source. The local store points at an ephemeral temp location, so the test starts empty and never reads
/// the real persisted cache (Tier 1, ADR-0008).
struct RepositoryFallbackTests {
    @Test
    func test_repository_remoteFailure_fallsBackToBundled_inAppContext() async throws {
        let repository = DefaultSakeShopRepository(
            remote: FailingShopDataSource(),
            local: LocalShopDataSource(fileURL: Self.ephemeralCacheURL()),
            bundled: BundledShopDataSource(),
            cache: ShopCache()
        )

        let shops = try await repository.shops()

        #expect(shops.count == 10)
    }

    private static func ephemeralCacheURL() -> URL {
        FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
            .appendingPathComponent("shops.json", isDirectory: false)
    }
}
