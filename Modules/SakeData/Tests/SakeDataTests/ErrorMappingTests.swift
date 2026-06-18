import Foundation
import Networking
import SakeDomain
import Testing
@testable import SakeData

struct ErrorMappingTests {
    @Test func test_errorMapping_coversTransportAndDecoding() async throws {
        // Direct mapping of the taxonomy edges.
        #expect(DefaultSakeShopRepository.sakeError(from: HTTPError.offline) == .offline)
        #expect(DefaultSakeShopRepository.sakeError(from: HTTPError.timeout) == .offline)
        #expect(DefaultSakeShopRepository.sakeError(from: HTTPError.transport) == .offline)
        #expect(DefaultSakeShopRepository.sakeError(from: HTTPError.status(503)) == .server(status: 503))
        #expect(DefaultSakeShopRepository.sakeError(from: HTTPError.invalidResponse) == .unknown)

        let decodingError = DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "bad"))
        #expect(DefaultSakeShopRepository.sakeError(from: decodingError) == .decoding)

        // An already-domain error passes through unchanged.
        #expect(DefaultSakeShopRepository.sakeError(from: SakeError.server(status: 404)) == .server(status: 404))

        // End-to-end: remote throws a status, cache empty, bundled also fails → mapped SakeError.
        let remote = MockShopDataSource(outcome: .failure(HTTPError.status(500)))
        let bundled = MockShopDataSource(outcome: .failure(DecodingError.dataCorrupted(
            .init(codingPath: [], debugDescription: "bundled corrupt")
        )))
        let sut = DefaultSakeShopRepository(
            remote: remote,
            local: LocalShopDataSource.inMemory(),
            bundled: bundled,
            cache: ShopCache()
        )

        await #expect(throws: SakeError.decoding) {
            _ = try await sut.shops()
        }
    }

    @Test func test_errorMapping_serverStatus_fromRemoteResponse_propagates() async throws {
        // Remote fails with a 503, no cache, bundled missing → repository surfaces .server(503).
        let remote = MockShopDataSource(outcome: .failure(HTTPError.status(503)))
        let bundled = MockShopDataSource(outcome: .failure(HTTPError.status(503)))
        let sut = DefaultSakeShopRepository(
            remote: remote,
            local: LocalShopDataSource.inMemory(),
            bundled: bundled,
            cache: ShopCache()
        )

        await #expect(throws: SakeError.server(status: 503)) {
            _ = try await sut.shops()
        }
    }
}
