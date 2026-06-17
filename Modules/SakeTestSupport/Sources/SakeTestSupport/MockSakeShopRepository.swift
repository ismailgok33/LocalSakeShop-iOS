import SakeDomain

/// Shared mock of `SakeShopRepository` for downstream (SakeData / feature) tests.
/// `@unchecked Sendable` is safe: each test owns its instance and drives it from a single task,
/// so `outcome`/`callCount` are never accessed concurrently.
public final class MockSakeShopRepository: SakeShopRepository, @unchecked Sendable {
    public enum Outcome {
        case success([SakeShop])
        case failure(any Error)
    }

    public var outcome: Outcome
    public private(set) var callCount = 0

    public init(outcome: Outcome) {
        self.outcome = outcome
    }

    public func shops() async throws -> [SakeShop] {
        callCount += 1
        switch outcome {
        case let .success(shops):
            return shops
        case let .failure(error):
            throw error
        }
    }
}
