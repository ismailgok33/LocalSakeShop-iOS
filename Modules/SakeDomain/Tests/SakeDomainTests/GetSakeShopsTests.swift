import Foundation
import Testing
@testable import SakeDomain

struct GetSakeShopsTests {
    @Test func `get sake shops when repository succeeds returns shops`() async throws {
        let shops = try [makeShop(name: "Endo Brewery")]
        let repository = StubSakeShopRepository(outcome: .success(shops))
        let sut = GetSakeShops(repository: repository)

        let result = try await sut()

        #expect(result == shops)
        #expect(repository.callCount == 1)
    }

    @Test func `get sake shops when repository throws propagates sake error`() async {
        let repository = StubSakeShopRepository(outcome: .failure(SakeError.offline))
        let sut = GetSakeShops(repository: repository)

        await #expect(throws: SakeError.offline) {
            _ = try await sut()
        }
    }

    @Test func `synthesized ID is deterministic and name bearing`() {
        let coordinate = Coordinate(latitude: 36.644257, longitude: 138.18668)

        let first = SakeShop.synthesizedID(name: "信州スシサカバ 寿しなの", coordinate: coordinate)
        let second = SakeShop.synthesizedID(name: "信州スシサカバ 寿しなの", coordinate: coordinate)

        #expect(first == second)
        #expect(first.contains("信州スシサカバ"))
        #expect(first.hasSuffix("36.64426-138.18668"))
    }

    private func makeShop(
        name: String,
        latitude: Double = 36.6,
        longitude: Double = 138.1
    ) throws -> SakeShop {
        let coordinate = Coordinate(latitude: latitude, longitude: longitude)
        return try SakeShop(
            id: SakeShop.synthesizedID(name: name, coordinate: coordinate),
            name: name,
            description: "A shop.",
            pictureURL: nil,
            rating: 4.0,
            address: "Nagano",
            coordinate: coordinate,
            googleMapsURL: #require(URL(string: "https://maps.example")),
            websiteURL: nil
        )
    }
}
