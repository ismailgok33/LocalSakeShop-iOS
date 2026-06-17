/// Domain error taxonomy. SakeData maps transport/decoding failures onto these cases; the
/// presentation layer maps them to a localized `UserFacingError`.
public enum SakeError: Error, Equatable, Sendable {
    case offline
    case decoding
    case server(status: Int)
    case unknown
}
