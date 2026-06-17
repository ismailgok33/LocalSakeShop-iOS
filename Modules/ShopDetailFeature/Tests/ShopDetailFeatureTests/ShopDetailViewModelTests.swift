import Foundation
import SakeDomain
import Testing
@testable import ShopDetailFeature

@MainActor
struct ShopDetailViewModelTests {
    @Test func test_openAddress_buildsMapItemFromCoordinates() throws {
        let coordinate = Coordinate(latitude: 36.644257, longitude: 138.18668)
        let shop = try makeShop(name: "Kadode", coordinate: coordinate)
        let mapsOpener = SpyMapsOpener()
        let sut = makeSUT(shop: shop, mapsOpener: mapsOpener)

        sut.openAddress()

        let call = try #require(mapsOpener.calls.first)
        #expect(mapsOpener.calls.count == 1)
        #expect(call.coordinate == coordinate)
        #expect(call.name == "Kadode")
    }

    @Test func test_openAddress_fallsBackToGoogleMapsURL() throws {
        let googleMapsURL = try #require(URL(string: "https://maps.app.goo.gl/4z71FzXNYYM5oT2GA"))
        let shop = try makeShop(name: "Kadode", googleMapsURL: googleMapsURL)
        let mapsOpener = SpyMapsOpener()
        let sut = makeSUT(shop: shop, mapsOpener: mapsOpener)

        sut.openAddress()

        let call = try #require(mapsOpener.calls.first)
        #expect(call.fallbackURL == googleMapsURL)
    }

    @Test func test_openWebsite_opensSafariTab() throws {
        let websiteURL = try #require(URL(string: "https://www.sushinano.com/"))
        let shop = try makeShop(name: "Sushinano", websiteURL: websiteURL)
        let webOpener = SpyWebOpener()
        let sut = makeSUT(shop: shop, webOpener: webOpener)

        #expect(sut.hasWebsite)

        sut.openWebsite()

        #expect(webOpener.openedURLs == [websiteURL])
    }

    @Test func test_openWebsite_absentWebsite_disablesButton() throws {
        let shop = try makeShop(name: "Midori Nagano", websiteURL: nil)
        let webOpener = SpyWebOpener()
        let sut = makeSUT(shop: shop, webOpener: webOpener)

        #expect(sut.hasWebsite == false)

        sut.openWebsite()

        #expect(webOpener.openedURLs.isEmpty)
    }

    @Test func test_detail_nilPicture_showsPlaceholder() throws {
        let shop = try makeShop(name: "Midori Nagano", pictureURL: nil)
        let sut = makeSUT(shop: shop)

        #expect(sut.pictureURL == nil)
    }

    @Test func test_detail_rendersAllFields() throws {
        let coordinate = Coordinate(latitude: 36.644257, longitude: 138.18668)
        let pictureURL = try #require(URL(string: "https://example.com/p.jpg"))
        let websiteURL = try #require(URL(string: "https://www.sushinano.com/"))
        let shop = try makeShop(
            name: "信州スシサカバ 寿しなの",
            coordinate: coordinate,
            pictureURL: pictureURL,
            websiteURL: websiteURL
        )
        let sut = makeSUT(shop: shop)

        #expect(sut.name == "信州スシサカバ 寿しなの")
        #expect(sut.description == "A shop.")
        #expect(sut.address == "Nagano")
        #expect(sut.rating == 4.0)
        #expect(sut.pictureURL == pictureURL)
        #expect(sut.hasWebsite)
    }

    // MARK: - Helpers

    private func makeSUT(
        shop: SakeShop,
        mapsOpener: SpyMapsOpener = SpyMapsOpener(),
        webOpener: SpyWebOpener = SpyWebOpener()
    ) -> ShopDetailViewModel {
        ShopDetailViewModel(shop: shop, mapsOpener: mapsOpener, webOpener: webOpener)
    }

    private func makeShop(
        name: String,
        coordinate: Coordinate = Coordinate(latitude: 36.6, longitude: 138.1),
        pictureURL: URL? = nil,
        googleMapsURL: URL? = nil,
        websiteURL: URL? = nil
    ) throws -> SakeShop {
        try SakeShop(
            id: SakeShop.synthesizedID(name: name, coordinate: coordinate),
            name: name,
            description: "A shop.",
            pictureURL: pictureURL,
            rating: 4.0,
            address: "Nagano",
            coordinate: coordinate,
            googleMapsURL: googleMapsURL ?? #require(URL(string: "https://maps.example")),
            websiteURL: websiteURL
        )
    }
}
