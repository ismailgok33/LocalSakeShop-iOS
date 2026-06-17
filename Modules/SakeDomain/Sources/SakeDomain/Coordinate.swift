/// A geographic coordinate. Decoded from the wire's `[latitude, longitude]` array (see SakeData).
public struct Coordinate: Equatable, Sendable {
    public let latitude: Double
    public let longitude: Double

    public init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
    }
}
