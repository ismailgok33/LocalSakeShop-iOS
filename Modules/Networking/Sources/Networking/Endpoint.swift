import Foundation

/// A typed description of an API endpoint, resolved against a base URL into an `HTTPRequest`.
public struct Endpoint: Sendable, Equatable {
    public let path: String
    public let method: HTTPMethod
    public let queryItems: [String: String]
    public let headers: [String: String]

    public init(
        path: String,
        method: HTTPMethod = .get,
        queryItems: [String: String] = [:],
        headers: [String: String] = [:]
    ) {
        self.path = path
        self.method = method
        self.queryItems = queryItems
        self.headers = headers
    }

    public func request(baseURL: URL) throws -> HTTPRequest {
        let resolved = baseURL.appendingPathComponent(path)
        guard var components = URLComponents(url: resolved, resolvingAgainstBaseURL: false) else {
            throw HTTPError.invalidResponse
        }
        if !queryItems.isEmpty {
            // Sorted for deterministic URLs (testable, cache-friendly).
            components.queryItems = queryItems
                .map { URLQueryItem(name: $0.key, value: $0.value) }
                .sorted { $0.name < $1.name }
        }
        guard let url = components.url else {
            throw HTTPError.invalidResponse
        }
        return HTTPRequest(url: url, method: method, headers: headers, body: nil)
    }
}
