import SakeDomain

/// Dedicated test double for `SakeShopRepository`, kept in its own file (not inline in a test).
/// SakeDomain's own tests use a local double to avoid a package cycle with the shared
/// `SakeTestSupport` (which itself depends on SakeDomain).
///
/// `@unchecked Sendable` is safe here: each test owns its own instance and drives it from a single
/// task, so `outcome`/`callCount` are never accessed concurrently.
final class StubSakeShopRepository: SakeShopRepository, @unchecked Sendable {
    enum Outcome {
        case success([SakeShop])
        case failure(Error)
    }

    var outcome: Outcome
    private(set) var callCount = 0

    init(outcome: Outcome) {
        self.outcome = outcome
    }

    func shops() async throws -> [SakeShop] {
        callCount += 1
        switch outcome {
        case let .success(shops):
            return shops
        case let .failure(error):
            throw error
        }
    }
}
