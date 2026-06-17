import SakeDomain
@testable import SakeData

/// Local test double for the package-internal `ShopDataSource`. Lives in SakeData's *own* test target
/// (not in `SakeTestSupport`) because `SakeTestSupport` depending on SakeData would create a package
/// cycle — SakeData already depends on SakeTestSupport for fixtures.
///
/// `@unchecked Sendable` is safe here: each test owns its instance and drives it from a single task, so
/// `outcome`/`loadCount` are never accessed concurrently.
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
