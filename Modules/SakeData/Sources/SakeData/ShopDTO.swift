import Foundation

/// Decodable mirror of a single shop on the wire (see `02-data-contract.md`).
///
/// The wire has quirks this DTO absorbs faithfully:
/// - `coordinates` is a fixed-length `[latitude, longitude]` array, not an object — decoded via a
///   custom `init(from:)` that rejects any other shape.
/// - `picture` is nullable (`null` for *Midori Nagano*).
/// - `website` is treated as optional (absent → `nil`).
/// - there is no `id` field; identity is synthesized later by ``ShopMapper``.
struct ShopDTO: Decodable, Equatable {
    let name: String
    let description: String
    let picture: String?
    let rating: Double
    let address: String
    let latitude: Double
    let longitude: Double
    let googleMapsLink: String
    let website: String?

    private enum CodingKeys: String, CodingKey {
        case name
        case description
        case picture
        case rating
        case address
        case coordinates
        case googleMapsLink = "google_maps_link"
        case website
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        name = try container.decode(String.self, forKey: .name)
        description = try container.decode(String.self, forKey: .description)
        picture = try container.decodeIfPresent(String.self, forKey: .picture)
        rating = try container.decode(Double.self, forKey: .rating)
        address = try container.decode(String.self, forKey: .address)
        googleMapsLink = try container.decode(String.self, forKey: .googleMapsLink)
        website = try container.decodeIfPresent(String.self, forKey: .website)

        let coordinates = try container.decode([Double].self, forKey: .coordinates)
        guard coordinates.count == 2 else {
            throw DecodingError.dataCorruptedError(
                forKey: .coordinates,
                in: container,
                debugDescription: "Expected a [latitude, longitude] array of length 2, got \(coordinates.count)."
            )
        }
        latitude = coordinates[0]
        longitude = coordinates[1]
    }
}
