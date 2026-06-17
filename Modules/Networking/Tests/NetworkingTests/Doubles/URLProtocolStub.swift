import Foundation

/// Intercepts `URLSession` requests in tests and returns a canned response or error.
/// Dedicated double file (not inline in a test). Tests using it run serialized (see the suite),
/// since the stub is shared static state.
final class URLProtocolStub: URLProtocol, @unchecked Sendable {
    struct Stub {
        let data: Data?
        let response: URLResponse?
        let error: Error?
    }

    nonisolated(unsafe) static var stub: Stub?

    static func setStub(data: Data? = nil, response: URLResponse? = nil, error: Error? = nil) {
        stub = Stub(data: data, response: response, error: error)
    }

    static func reset() {
        stub = nil
    }

    override static func canInit(with _: URLRequest) -> Bool {
        true
    }

    override static func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let stub = URLProtocolStub.stub else {
            client?.urlProtocolDidFinishLoading(self)
            return
        }
        if let error = stub.error {
            client?.urlProtocol(self, didFailWithError: error)
            return
        }
        if let response = stub.response {
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        }
        if let data = stub.data {
            client?.urlProtocol(self, didLoad: data)
        }
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
