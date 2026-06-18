import Foundation
import SakeDomain

/// The on-disk mirror of `SakeShop`. The domain entity stays free of serialization — exactly as
/// ``ShopDTO`` keeps the *wire* format out of the domain — so SakeData owns this persistence
/// representation (ADR-0008). The cache stores an already-mapped snapshot, so the synthesized `id` is
/// persisted and restored verbatim; loading does not re-run ``ShopMapper``.
struct PersistedShop: Codable, Equatable {
    let id: String
    let name: String
    let description: String
    let pictureURL: URL?
    let rating: Double
    let address: String
    let latitude: Double
    let longitude: Double
    let googleMapsURL: URL
    let websiteURL: URL?

    init(_ shop: SakeShop) {
        id = shop.id
        name = shop.name
        description = shop.description
        pictureURL = shop.pictureURL
        rating = shop.rating
        address = shop.address
        latitude = shop.coordinate.latitude
        longitude = shop.coordinate.longitude
        googleMapsURL = shop.googleMapsURL
        websiteURL = shop.websiteURL
    }

    var shop: SakeShop {
        SakeShop(
            id: id,
            name: name,
            description: description,
            pictureURL: pictureURL,
            rating: rating,
            address: address,
            coordinate: Coordinate(latitude: latitude, longitude: longitude),
            googleMapsURL: googleMapsURL,
            websiteURL: websiteURL
        )
    }
}
