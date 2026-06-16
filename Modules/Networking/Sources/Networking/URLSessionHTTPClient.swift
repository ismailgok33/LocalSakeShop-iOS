import Foundation

/// `HTTPClient` backed by `URLSession`. Maps `URLError` and non-2xx statuses onto `HTTPError`.
public struct URLSessionHTTPClient: HTTPClient {
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func send(_ request: HTTPRequest) async throws -> HTTPResponse {
        var urlRequest = URLRequest(url: request.url)
        urlRequest.httpMethod = request.method.rawValue
        urlRequest.httpBody = request.body
        for (field, value) in request.headers {
            urlRequest.setValue(value, forHTTPHeaderField: field)
        }

        do {
            let (data, response) = try await session.data(for: urlRequest)
            guard let http = response as? HTTPURLResponse else {
                throw HTTPError.invalidResponse
            }
            guard (200 ..< 300).contains(http.statusCode) else {
                throw HTTPError.status(http.statusCode)
            }
            return HTTPResponse(status: http.statusCode, data: data, headers: Self.headers(from: http))
        } catch let error as HTTPError {
            throw error
        } catch let error as URLError {
            throw Self.map(error)
        } catch {
            throw HTTPError.transport
        }
    }

    private static func map(_ error: URLError) -> HTTPError {
        switch error.code {
        case .notConnectedToInternet: .offline
        case .timedOut: .timeout
        default: .transport
        }
    }

    private static func headers(from response: HTTPURLResponse) -> [String: String] {
        response.allHeaderFields.reduce(into: [String: String]()) { result, pair in
            if let key = pair.key as? String, let value = pair.value as? String {
                result[key] = value
            }
        }
    }
}
