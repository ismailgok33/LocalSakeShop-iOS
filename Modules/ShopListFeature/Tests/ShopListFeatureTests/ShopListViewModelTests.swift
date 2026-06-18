import DesignSystem
import Foundation
import SakeDomain
import SakeTestSupport
import Testing
@testable import ShopListFeature

@MainActor
struct ShopListViewModelTests {
    @Test func test_shopListViewModel_loadSuccess_setsLoaded() async throws {
        let shops = try [makeShop(name: "Endo Brewery"), makeShop(name: "Kadode")]
        let sut = makeSUT(.success(shops))

        await sut.load()

        #expect(sut.state == .loaded(shops))
    }

    @Test func test_shopListViewModel_loadEmpty_setsEmpty() async {
        let sut = makeSUT(.success([]))

        await sut.load()

        #expect(sut.state == .empty)
    }

    @Test func test_shopListViewModel_loadFailure_setsError() async {
        let sut = makeSUT(.failure(SakeError.offline))

        await sut.load()

        let expected = UserFacingError(sakeError: .offline)
        #expect(sut.state == .error(expected))
    }

    @Test func test_shopListViewModel_retry_reloads() async throws {
        let shops = try [makeShop(name: "Endo Brewery")]
        let repository = MockSakeShopRepository(outcome: .failure(SakeError.offline))
        let sut = ShopListViewModel(getSakeShops: GetSakeShops(repository: repository))

        await sut.load()
        #expect(sut.state == .error(UserFacingError(sakeError: .offline)))

        repository.outcome = .success(shops)
        await sut.retry()

        #expect(sut.state == .loaded(shops))
        #expect(repository.callCount == 2)
    }

    @Test func test_shopListViewModel_refresh_refetchesAndSetsLoaded() async throws {
        let initial = try [makeShop(name: "Endo Brewery")]
        let repository = MockSakeShopRepository(outcome: .success(initial))
        let sut = ShopListViewModel(getSakeShops: GetSakeShops(repository: repository))

        await sut.load()
        #expect(sut.state == .loaded(initial))

        let updated = try [makeShop(name: "Endo Brewery"), makeShop(name: "Kadode")]
        repository.outcome = .success(updated)
        await sut.refresh()

        #expect(sut.state == .loaded(updated))
        #expect(repository.callCount == 2)
    }

    // MARK: - Helpers

    private func makeSUT(_ outcome: MockSakeShopRepository.Outcome) -> ShopListViewModel {
        let repository = MockSakeShopRepository(outcome: outcome)
        return ShopListViewModel(getSakeShops: GetSakeShops(repository: repository))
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
