import Foundation
import Networking
import SakeDomain
import SakeTestSupport
import Testing
@testable import SakeData

/// Network-backed repository behavior. Serialized because `URLProtocolStub` uses process-global state.
@Suite(.serialized)
struct DefaultSakeShopRepositoryTests {
    @Test func test_repository_remoteSuccess_returnsAndCaches() async throws {
        let url = try #require(URL(string: "https://example.com"))
        let response = try #require(HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil))
        URLProtocolStub.setStub(data: ShopFixtures.sampleJSONData, response: response)
        defer { URLProtocolStub.reset() }

        let cache = ShopCache()
        let bundled = MockShopDataSource(outcome: .failure(SampleError.shouldNotBeCalled))
        let sut = makeSUT(cache: cache, bundled: bundled)

        let shops = try await sut.shops()

        #expect(shops.count == 4)
        // On success the bundled fallback is never consulted.
        #expect(bundled.loadCount == 0)
        // The successful fetch was written to the cache.
        let cached = await cache.load()
        #expect(cached?.map(\.id) == shops.map(\.id))
    }

    @Test func test_repository_remoteFailure_fallsBackToCache_thenBundled() async throws {
        // Arrange a primed cache and a failing remote (offline).
        URLProtocolStub.setStub(error: URLError(.notConnectedToInternet))
        defer { URLProtocolStub.reset() }

        let cachedShops = try ShopMapper.map(
            JSONDecoder().decode([ShopDTO].self, from: ShopFixtures.sampleJSONData)
        )
        let cache = ShopCache(cachedShops: cachedShops)
        let bundled = MockShopDataSource(outcome: .failure(SampleError.shouldNotBeCalled))
        let cacheBackedSUT = makeSUT(cache: cache, bundled: bundled)

        // Remote fails → cache hit → bundled untouched.
        let fromCache = try await cacheBackedSUT.shops()
        #expect(fromCache.map(\.id) == cachedShops.map(\.id))
        #expect(bundled.loadCount == 0)

        // Now with an empty cache → remote fails → bundled is used.
        let bundledShops = try ShopMapper.map(
            JSONDecoder().decode([ShopDTO].self, from: ShopFixtures.sampleJSONData)
        )
        let bundledSource = MockShopDataSource(outcome: .success(bundledShops))
        let bundledBackedSUT = makeSUT(cache: ShopCache(), bundled: bundledSource)

        let fromBundled = try await bundledBackedSUT.shops()
        #expect(fromBundled.map(\.id) == bundledShops.map(\.id))
        #expect(bundledSource.loadCount == 1)
    }

    private func makeSUT(cache: ShopCache, bundled: any ShopDataSource) -> DefaultSakeShopRepository {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [URLProtocolStub.self]
        let client = URLSessionHTTPClient(session: URLSession(configuration: configuration))
        guard let baseURL = URL(string: "https://example.com") else {
            // Constant URL; unreachable. Falls back to a valid placeholder rather than force-unwrapping.
            return DefaultSakeShopRepository(
                remote: MockShopDataSource(outcome: .failure(SampleError.shouldNotBeCalled)),
                bundled: bundled,
                cache: cache
            )
        }
        let remote = RemoteShopDataSource(client: client, baseURL: baseURL)
        return DefaultSakeShopRepository(remote: remote, bundled: bundled, cache: cache)
    }

    private enum SampleError: Error {
        case shouldNotBeCalled
    }
}
