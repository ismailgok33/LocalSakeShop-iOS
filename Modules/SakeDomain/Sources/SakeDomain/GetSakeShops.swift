/// Use case: fetch the list of sake shops. A seam for future sorting/filtering, kept thin for now.
public struct GetSakeShops: Sendable {
    private let repository: any SakeShopRepository

    public init(repository: any SakeShopRepository) {
        self.repository = repository
    }

    public func callAsFunction() async throws -> [SakeShop] {
        try await repository.shops()
    }
}
