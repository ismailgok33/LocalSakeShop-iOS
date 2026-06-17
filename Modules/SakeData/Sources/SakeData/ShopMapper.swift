import Foundation
import SakeDomain

/// Maps a wire ``ShopDTO`` onto the domain's `SakeShop`.
///
/// Responsibilities (per `02-data-contract.md`):
/// - synthesize a stable identity (the wire has no `id`) via `SakeShop.synthesizedID`,
/// - attempt an `http://` → `https://` upgrade on picture and website URLs, degrading gracefully to
///   `nil` (never crashing) when a value is absent, empty, or unparseable,
/// - clamp `rating` into `0...5`.
enum ShopMapper {
    /// Maps a single DTO. Throws only when a *required* URL (`google_maps_link`) is unparseable, so
    /// that a malformed feed surfaces as a decoding-class failure rather than silently dropping data.
    static func map(_ dto: ShopDTO) throws -> SakeShop {
        guard let googleMapsURL = upgradedURL(from: dto.googleMapsLink) else {
            throw MappingError.invalidGoogleMapsLink
        }
        let coordinate = Coordinate(latitude: dto.latitude, longitude: dto.longitude)
        return SakeShop(
            id: SakeShop.synthesizedID(name: dto.name, coordinate: coordinate),
            name: dto.name,
            description: dto.description,
            pictureURL: upgradedURL(from: dto.picture),
            rating: clampedRating(dto.rating),
            address: dto.address,
            coordinate: coordinate,
            googleMapsURL: googleMapsURL,
            websiteURL: upgradedURL(from: dto.website)
        )
    }

    /// Maps a batch, preserving order. A single malformed required field fails the whole batch so the
    /// repository can fall back to cache/bundled rather than render a partial list.
    static func map(_ dtos: [ShopDTO]) throws -> [SakeShop] {
        try dtos.map(map)
    }

    /// Returns an `https`-preferring `URL`, or `nil` for absent/empty/unparseable input.
    /// An `http://` scheme is rewritten to `https://`; any other scheme is passed through untouched.
    private static func upgradedURL(from raw: String?) -> URL? {
        guard let raw, !raw.isEmpty else { return nil }
        guard var components = URLComponents(string: raw) else { return nil }
        if components.scheme?.lowercased() == "http" {
            components.scheme = "https"
        }
        return components.url
    }

    private static func clampedRating(_ rating: Double) -> Double {
        min(max(rating, 0), 5)
    }

    enum MappingError: Error, Equatable {
        case invalidGoogleMapsLink
    }
}
