import SakeDomain
@testable import SakeData

/// Local test double for the package-internal `ShopDataSource`. Lives in SakeData's *own* test target
/// (not in `SakeTestSupport`) because `SakeTestSupport` depending on SakeData would create a package
/// cycle — SakeData already depends on SakeTestSupport for fixtures.
///
/// `@unchecked Sendable` is safe here: `load()` may run on the repository's background revalidation task
/// (Tier-1 SWR), but refreshes are coalesced — never concurrent — and each test reads `loadCount` only
/// after draining the in-flight refresh, so every access is serialized by `await`, never overlapping.
final class MockShopDataSource: ShopDataSource, @unchecked Sendable {
    enum Outcome {
        case success([SakeShop])
        case failure(any Error)
    }

    var outcome: Outcome
    private(set) var loadCount = 0

    init(outcome: Outcome) {
        self.outcome = outcome
    }

    func load() async throws -> [SakeShop] {
        loadCount += 1
        switch outcome {
        case let .success(shops):
            return shops
        case let .failure(error):
            throw error
        }
    }
}
