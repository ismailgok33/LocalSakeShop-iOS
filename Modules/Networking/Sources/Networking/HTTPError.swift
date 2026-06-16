/// Transport error taxonomy. SakeData maps these onto the domain's `SakeError`.
public enum HTTPError: Error, Equatable, Sendable {
    case offline
    case timeout
    case status(Int)
    case invalidResponse
    case transport
}
