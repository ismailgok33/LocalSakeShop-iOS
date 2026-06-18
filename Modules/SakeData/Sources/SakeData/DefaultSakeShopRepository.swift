import Foundation
import Networking
import SakeDomain

/// The domain's `SakeShopRepository`, implemented with a **local-first / stale-while-revalidate** policy
/// (Tier 1, ADR-0008):
///
/// 1. return the in-memory `cache` if warm,
/// 2. else return the persisted disk snapshot (warming the cache) — the last successful fetch, shown
///    instantly on a cold start,
/// 3. else (first run / nothing persisted) seed from the `bundled` snapshot and persist it,
/// 4. in every case, fire a background remote refresh that maps + writes back to disk + the cache, so the
///    fresh data lands on the *next* query — a pull contract, not a live push (the Tier-1/Tier-2 line).
///
/// A remote failure with data already served is swallowed. Only a genuine cold failure — no cache, no
/// disk, and the bundled read also fails — maps onto `SakeError` and throws, so the UI always gets a
/// typed, presentable error rather than a raw transport/decoding error.
public struct DefaultSakeShopRepository: SakeShopRepository {
    private let remote: any ShopDataSource
    private let local: any PersistentShopDataSource
    private let bundled: any ShopDataSource
    private let cache: ShopCache
    private let revalidator = Revalidator()

    public init(
        remote: any ShopDataSource,
        local: any PersistentShopDataSource = LocalShopDataSource(),
        bundled: any ShopDataSource = BundledShopDataSource(),
        cache: ShopCache = ShopCache()
    ) {
        self.remote = remote
        self.local = local
        self.bundled = bundled
        self.cache = cache
    }

    public func shops() async throws -> [SakeShop] {
        // 1. In-memory cache — warmest, within-process.
        if let cached = await cache.load(), !cached.isEmpty {
            await scheduleRevalidation()
            return cached
        }
        // 2. Disk — survives relaunch: the last successful fetch, shown instantly on cold start.
        if let persisted = try? await local.load(), !persisted.isEmpty {
            await cache.save(persisted)
            await scheduleRevalidation()
            return persisted
        }
        // 3. First run / nothing persisted — seed from the bundled snapshot, persist it for an instant,
        //    offline-capable next launch, then revalidate so live data lands on the next query.
        do {
            let seed = try await bundled.load()
            await cache.save(seed)
            try? await local.save(seed)
            await scheduleRevalidation()
            return seed
        } catch {
            throw Self.sakeError(from: error)
        }
    }

    /// Fire-and-forget remote refresh that writes a successful result back to disk + the in-memory cache.
    /// Failures are swallowed (stale-while-revalidate): the caller already has data, and the fresh copy
    /// lands on the next query. Coalesced by ``Revalidator`` so concurrent reads don't stack refreshes.
    private func scheduleRevalidation() async {
        let remote = remote
        let local = local
        let cache = cache
        await revalidator.revalidate {
            guard let fresh = try? await remote.load() else { return }
            await cache.save(fresh)
            try? await local.save(fresh)
        }
    }

    /// Test seam: await the in-flight stale-while-revalidate refresh. Production code never needs this;
    /// the refresh is intentionally fire-and-forget.
    func awaitPendingRevalidation() async {
        await revalidator.drain()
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
