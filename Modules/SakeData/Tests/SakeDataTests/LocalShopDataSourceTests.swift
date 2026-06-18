import Foundation
import SakeDomain
import SakeTestSupport
import Testing
@testable import SakeData

/// Disk-backed local store: round-trip persistence and self-healing on absent/corrupt data, exercised
/// through an in-memory `FileStore` so no real filesystem is touched (Tier 1, ADR-0008).
struct LocalShopDataSourceTests {
    @Test func test_localShopDataSource_saveThenLoad_roundTripsShops() async throws {
        let shops = try Self.sampleShops()
        let sut = LocalShopDataSource(fileStore: InMemoryFileStore(), fileURL: Self.fileURL)

        try await sut.save(shops)
        let loaded = try await sut.load()

        // Full value equality: the synthesized id, URLs, rating and coordinate all round-trip.
        #expect(loaded == shops)
    }

    @Test func test_localShopDataSource_loadWhenEmpty_throwsEmpty() async throws {
        let sut = LocalShopDataSource(fileStore: InMemoryFileStore(), fileURL: Self.fileURL)

        await #expect(throws: LocalShopDataSource.LocalShopStoreError.empty) {
            _ = try await sut.load()
        }
    }

    @Test func test_localShopDataSource_loadWhenStoredDataIsCorrupt_throwsError() async throws {
        let store = InMemoryFileStore(storage: [Self.fileURL: Data("not json".utf8)])
        let sut = LocalShopDataSource(fileStore: store, fileURL: Self.fileURL)

        // A corrupt cache surfaces as a thrown error → the repository re-seeds from bundled (self-heals).
        await #expect(throws: (any Error).self) {
            _ = try await sut.load()
        }
    }

    private static let fileURL = URL(fileURLWithPath: "/shops.json")

    private static func sampleShops() throws -> [SakeShop] {
        try ShopMapper.map(JSONDecoder().decode([ShopDTO].self, from: ShopFixtures.sampleJSONData))
    }
}
