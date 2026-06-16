/// Source of sake shops. Implemented in SakeData; the domain only knows this protocol.
public protocol SakeShopRepository: Sendable {
    func shops() async throws -> [SakeShop]
}
