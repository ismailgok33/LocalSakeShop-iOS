import Foundation
import Networking
import SakeDomain
import SakeTestSupport
import Testing
@testable import SakeData

/// Local-first / stale-while-revalidate repository behavior (Tier 1, ADR-0008). The remote source is a
/// simple `MockShopDataSource` (no URL stub needed) and the disk is an in-memory `FileStore`, so these
/// run deterministically without the network or the filesystem.
struct DefaultSakeShopRepositoryTests {
    @Test func test_repository_persistedPresent_servesImmediatelyThenRevalidatesToFresh() async throws {
        let fresh = try Self.sampleShops()
        let stale = Array(fresh.prefix(2))
        let local = LocalShopDataSource.inMemory()
        try await local.save(stale) // seed disk with the stale snapshot

        let remote = MockShopDataSource(outcome: .success(fresh))
        let bundled = MockShopDataSource(outcome: .failure(SampleError.shouldNotBeCalled))
        let sut = DefaultSakeShopRepository(remote: remote, local: local, bundled: bundled, cache: ShopCache())

        // 1. Persisted (stale) data is served immediately; the bundled seed is never consulted.
        let first = try await sut.shops()
        #expect(first.map(\.id) == stale.map(\.id))
        #expect(bundled.loadCount == 0)

        // 2. The background revalidation writes the fresh remote result back to disk.
        await sut.awaitPendingRevalidation()
        #expect(remote.loadCount == 1)
        let onDisk = try await local.load()
        #expect(onDisk.map(\.id) == fresh.map(\.id))

        // 3. The next query is fresh — the revalidated data landed on the next read, not pushed live.
        let second = try await sut.shops()
        #expect(second.map(\.id) == fresh.map(\.id))
        await sut.awaitPendingRevalidation() // drain the 2nd refresh so no task outlives the test
    }

    @Test func test_repository_firstRun_noPersisted_seedsFromBundledAndPersists() async throws {
        let bundledShops = try Self.sampleShops()
        let local = LocalShopDataSource.inMemory() // nothing persisted yet
        // Remote fails so the background refresh is a no-op and the seed remains on disk to assert on.
        let remote = MockShopDataSource(outcome: .failure(URLError(.notConnectedToInternet)))
        let bundled = MockShopDataSource(outcome: .success(bundledShops))
        let sut = DefaultSakeShopRepository(remote: remote, local: local, bundled: bundled, cache: ShopCache())

        let first = try await sut.shops()
        #expect(first.map(\.id) == bundledShops.map(\.id))
        #expect(bundled.loadCount == 1)

        // The bundled seed was persisted for the next launch.
        await sut.awaitPendingRevalidation()
        let onDisk = try await local.load()
        #expect(onDisk.map(\.id) == bundledShops.map(\.id))
    }

    @Test func test_repository_remoteFailureWithPersisted_returnsPersisted_andDoesNotThrow() async throws {
        let persisted = try Self.sampleShops()
        let local = LocalShopDataSource.inMemory()
        try await local.save(persisted)

        let remote = MockShopDataSource(outcome: .failure(URLError(.timedOut)))
        let bundled = MockShopDataSource(outcome: .failure(SampleError.shouldNotBeCalled))
        let sut = DefaultSakeShopRepository(remote: remote, local: local, bundled: bundled, cache: ShopCache())

        // Persisted data is returned without throwing, even though the remote is down.
        let result = try await sut.shops()
        #expect(result.map(\.id) == persisted.map(\.id))
        #expect(bundled.loadCount == 0)

        // The failed refresh left the persisted snapshot intact.
        await sut.awaitPendingRevalidation()
        #expect(remote.loadCount == 1)
        let onDisk = try await local.load()
        #expect(onDisk.map(\.id) == persisted.map(\.id))
    }

    private static func sampleShops() throws -> [SakeShop] {
        try ShopMapper.map(JSONDecoder().decode([ShopDTO].self, from: ShopFixtures.sampleJSONData))
    }

    private enum SampleError: Error {
        case shouldNotBeCalled
    }
}
