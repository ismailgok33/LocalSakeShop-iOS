import Foundation
import Networking
import SakeDomain

/// The domain's `SakeShopRepository`, implemented with a remote-first fallback policy:
///
/// 1. try `remote`; on success, write the cache and return,
/// 2. on failure, return the cache if present,
/// 3. otherwise fall back to the `bundled` source.
///
/// If every source fails, the original remote failure is mapped onto `SakeError` and rethrown — the UI
/// always gets a typed, presentable error rather than a raw transport/decoding error.
public struct DefaultSakeShopRepository: SakeShopRepository {
    private let remote: any ShopDataSource
    private let bundled: any ShopDataSource
    private let cache: ShopCache

    public init(
        remote: any ShopDataSource,
        bundled: any ShopDataSource = BundledShopDataSource(),
        cache: ShopCache = ShopCache()
    ) {
        self.remote = remote
        self.bundled = bundled
        self.cache = cache
    }

    public func shops() async throws -> [SakeShop] {
        do {
            let shops = try await remote.load()
            await cache.save(shops)
            return shops
        } catch {
            if let cached = await cache.load() {
                return cached
            }
            do {
                return try await bundled.load()
            } catch {
                throw Self.sakeError(from: error)
            }
        }
    }

    /// Maps transport/decoding failures onto the domain error taxonomy. Anything we don't recognize
    /// becomes `.unknown` so no raw `Error` ever escapes the data layer.
    static func sakeError(from error: any Error) -> SakeError {
        switch error {
        case let httpError as HTTPError:
            switch httpError {
            case .offline:
                .offline
            case .timeout, .transport:
                .offline
            case let .status(code):
                .server(status: code)
            case .invalidRequest, .invalidResponse:
                .unknown
            }
        case is DecodingError:
            .decoding
        case let sakeError as SakeError:
            sakeError
        default:
            .unknown
        }
    }
}
