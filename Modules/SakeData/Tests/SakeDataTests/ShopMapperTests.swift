import Foundation
import SakeDomain
import SakeTestSupport
import Testing
@testable import SakeData

struct ShopMapperTests {
    @Test func test_mapper_synthesizesStableId_andUpgradesHttpToHttps() throws {
        let dtos = try JSONDecoder().decode([ShopDTO].self, from: ShopFixtures.sampleJSONData)
        let shops = try ShopMapper.map(dtos)

        // First shop has an http:// Bing picture and an https website → picture upgraded, website kept.
        let bing = try #require(shops.first)
        #expect(bing.pictureURL?.scheme == "https")
        #expect(bing.pictureURL?
            .absoluteString == "https://ts1.mm.bing.net/th?id=OIP.GURnZicaENMLYBMZN9k1LwHaFS&pid=15.1")

        // Second shop has an http:// website → upgraded to https.
        let wholesaler = try #require(shops.first { $0.name == "長野県酒類販売(株)" })
        #expect(wholesaler.websiteURL?.scheme == "https")
        #expect(wholesaler.websiteURL?.absoluteString == "https://www.nagano-sake.com/")

        // Synthesized id is deterministic, name-bearing (CJK preserved), and coordinate-stamped.
        let expectedID = SakeShop.synthesizedID(name: bing.name, coordinate: bing.coordinate)
        #expect(bing.id == expectedID)

        // Stable across a fresh decode+map of the same bytes.
        let reDecoded = try JSONDecoder().decode([ShopDTO].self, from: ShopFixtures.sampleJSONData)
        let reMapped = try ShopMapper.map(reDecoded)
        #expect(reMapped.map(\.id) == shops.map(\.id))
    }

    @Test func test_mapper_nullPicture_mapsToNilURL() throws {
        let dtos = try JSONDecoder().decode([ShopDTO].self, from: ShopFixtures.sampleJSONData)
        let shops = try ShopMapper.map(dtos)

        let midori = try #require(shops.first { $0.name == "Midori Nagano" })
        #expect(midori.pictureURL == nil)
    }

    @Test func test_mapper_clampsRating_intoZeroToFive() throws {
        let dto = try makeDTO(rating: 7.5)
        let shop = try ShopMapper.map(dto)
        #expect(shop.rating == 5)

        let negative = try makeDTO(rating: -3)
        #expect(try ShopMapper.map(negative).rating == 0)

        let inRange = try makeDTO(rating: 4.3)
        #expect(try ShopMapper.map(inRange).rating == 4.3)
    }

    @Test func test_mapper_invalidGoogleMapsLink_throws() throws {
        let dto = try makeDTO(googleMapsLink: "")
        #expect(throws: ShopMapper.MappingError.invalidGoogleMapsLink) {
            _ = try ShopMapper.map(dto)
        }
    }

    /// Builds a single DTO via JSON so tests exercise the real `Decodable` path (the DTO has no
    /// memberwise init — `coordinates` is a custom-decoded array).
    private func makeDTO(rating: Double = 4.0, googleMapsLink: String = "https://example.com") throws -> ShopDTO {
        let json = Data(
            """
            [{
              "name": "Sample",
              "description": "d",
              "picture": null,
              "rating": \(rating),
              "address": "a",
              "coordinates": [36.6, 138.1],
              "google_maps_link": "\(googleMapsLink)",
              "website": null
            }]
            """.utf8
        )
        return try #require(try JSONDecoder().decode([ShopDTO].self, from: json).first)
    }
}
