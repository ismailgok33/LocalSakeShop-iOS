/// Sends an `HTTPRequest` and returns an `HTTPResponse`. The single seam the data layer depends on.
public protocol HTTPClient: Sendable {
    func send(_ request: HTTPRequest) async throws -> HTTPResponse
}
