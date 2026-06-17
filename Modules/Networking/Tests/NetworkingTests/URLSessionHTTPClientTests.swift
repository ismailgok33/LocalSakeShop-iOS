import Foundation
import Testing
@testable import Networking

@Suite(.serialized)
struct URLSessionHTTPClientTests {
    @Test func test_send_2xx_returnsResponse() async throws {
        let url = try #require(URL(string: "https://example.com/shops"))
        let body = Data("[]".utf8)
        let response = try #require(HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil))
        URLProtocolStub.setStub(data: body, response: response)
        defer { URLProtocolStub.reset() }

        let result = try await makeSUT().send(HTTPRequest(url: url))

        #expect(result.status == 200)
        #expect(result.data == body)
    }

    @Test func test_send_non2xx_throwsStatus() async throws {
        let url = try #require(URL(string: "https://example.com"))
        let response = try #require(HTTPURLResponse(url: url, statusCode: 503, httpVersion: nil, headerFields: nil))
        URLProtocolStub.setStub(data: Data(), response: response)
        defer { URLProtocolStub.reset() }

        await #expect(throws: HTTPError.status(503)) {
            _ = try await makeSUT().send(HTTPRequest(url: url))
        }
    }

    @Test func test_send_offline_throwsOffline() async throws {
        let url = try #require(URL(string: "https://example.com"))
        URLProtocolStub.setStub(error: URLError(.notConnectedToInternet))
        defer { URLProtocolStub.reset() }

        await #expect(throws: HTTPError.offline) {
            _ = try await makeSUT().send(HTTPRequest(url: url))
        }
    }

    @Test func test_send_timeout_throwsTimeout() async throws {
        let url = try #require(URL(string: "https://example.com"))
        URLProtocolStub.setStub(error: URLError(.timedOut))
        defer { URLProtocolStub.reset() }

        await #expect(throws: HTTPError.timeout) {
            _ = try await makeSUT().send(HTTPRequest(url: url))
        }
    }

    @Test func test_endpoint_buildsRequestWithQueryAndHeaders() throws {
        let base = try #require(URL(string: "https://example.com"))
        let endpoint = Endpoint(
            path: "shops",
            queryItems: ["q": "sake", "lang": "ja"],
            headers: ["Accept": "application/json"]
        )

        let request = try endpoint.request(baseURL: base)

        #expect(request.url.absoluteString == "https://example.com/shops?lang=ja&q=sake")
        #expect(request.headers["Accept"] == "application/json")
        #expect(request.method == .get)
    }

    private func makeSUT() -> URLSessionHTTPClient {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [URLProtocolStub.self]
        return URLSessionHTTPClient(session: URLSession(configuration: configuration))
    }
}
