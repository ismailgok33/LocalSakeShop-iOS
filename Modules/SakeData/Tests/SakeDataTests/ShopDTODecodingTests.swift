import Foundation
import SakeTestSupport
import Testing
@testable import SakeData

struct ShopDTODecodingTests {
    @Test func test_dto_decodesSamplePayload_includingNullPictureAndCoordinatesArray() throws {
        let dtos = try JSONDecoder().decode([ShopDTO].self, from: ShopFixtures.sampleJSONData)

        // The fixture carries the real edge cases: CJK names, a null picture, an http website,
        // a Bing `th?id=` image, a `.webp` image, and the `[lat,lng]` coordinates array.
        #expect(dtos.count == 4)

        let first = try #require(dtos.first)
        #expect(first.name == "信州スシサカバ 寿しなの")
        #expect(first.latitude == 36.644257)
        #expect(first.longitude == 138.18668)
        #expect(first.picture == "http://ts1.mm.bing.net/th?id=OIP.GURnZicaENMLYBMZN9k1LwHaFS&pid=15.1")

        let midori = try #require(dtos.first { $0.name == "Midori Nagano" })
        #expect(midori.picture == nil)
        #expect(midori.website == "https://www.eki-midori.com/nagano/")
    }

    @Test func test_dto_rejectsCoordinatesArray_ofWrongLength() {
        let json = Data(
            """
            [{
              "name": "Bad Coords",
              "description": "d",
              "picture": null,
              "rating": 4.0,
              "address": "a",
              "coordinates": [36.6],
              "google_maps_link": "https://example.com",
              "website": null
            }]
            """.utf8
        )

        #expect(throws: DecodingError.self) {
            _ = try JSONDecoder().decode([ShopDTO].self, from: json)
        }
    }

    @Test func test_dto_rejectsCoordinates_ofWrongShape() {
        let json = Data(
            """
            [{
              "name": "Bad Coords",
              "description": "d",
              "picture": null,
              "rating": 4.0,
              "address": "a",
              "coordinates": { "lat": 36.6, "lng": 138.1 },
              "google_maps_link": "https://example.com",
              "website": null
            }]
            """.utf8
        )

        #expect(throws: DecodingError.self) {
            _ = try JSONDecoder().decode([ShopDTO].self, from: json)
        }
    }

    @Test func test_dto_decodesMissingWebsite_asNil() throws {
        let json = Data(
            """
            [{
              "name": "No Website",
              "description": "d",
              "picture": null,
              "rating": 4.0,
              "address": "a",
              "coordinates": [36.6, 138.1],
              "google_maps_link": "https://example.com"
            }]
            """.utf8
        )

        let dto = try #require(try JSONDecoder().decode([ShopDTO].self, from: json).first)
        #expect(dto.website == nil)
    }
}
