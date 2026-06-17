import Foundation

/// A sake shop. The source data has no `id`, so identity is synthesized from the name and
/// coordinate — see ``synthesizedID(name:coordinate:)``.
public struct SakeShop: Identifiable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let description: String
    public let pictureURL: URL?
    public let rating: Double
    public let address: String
    public let coordinate: Coordinate
    public let googleMapsURL: URL
    public let websiteURL: URL?

    public init(
        id: String,
        name: String,
        description: String,
        pictureURL: URL?,
        rating: Double,
        address: String,
        coordinate: Coordinate,
        googleMapsURL: URL,
        websiteURL: URL?
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.pictureURL = pictureURL
        self.rating = rating
        self.address = address
        self.coordinate = coordinate
        self.googleMapsURL = googleMapsURL
        self.websiteURL = websiteURL
    }

    /// Deterministic, stable identity for a shop that has no `id` in the source data.
    /// Keeps letters/numbers of any script (so CJK names survive) and appends the coordinate.
    public static func synthesizedID(name: String, coordinate: Coordinate) -> String {
        let normalized = name.lowercased().precomposedStringWithCompatibilityMapping
        var scalars = String.UnicodeScalarView()
        for scalar in normalized.unicodeScalars {
            scalars.append(CharacterSet.alphanumerics.contains(scalar) ? scalar : "-")
        }
        let slug = String(scalars)
            .split(separator: "-", omittingEmptySubsequences: true)
            .joined(separator: "-")
        let latitude = String(format: "%.5f", coordinate.latitude)
        let longitude = String(format: "%.5f", coordinate.longitude)
        return "\(slug)-\(latitude)-\(longitude)"
    }
}
