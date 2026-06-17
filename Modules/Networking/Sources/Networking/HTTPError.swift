/// Transport error taxonomy. SakeData maps these onto the domain's `SakeError`.
public enum HTTPError: Error, Equatable, Sendable {
    case offline
    case timeout
    case status(Int)
    case invalidRequest
    case invalidResponse
    case transport
}
