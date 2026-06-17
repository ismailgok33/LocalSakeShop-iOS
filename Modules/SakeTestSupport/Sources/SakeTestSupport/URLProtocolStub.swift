import Foundation

/// A `URLProtocol` that stubs `URLSession` responses/errors for tests. Foundation-only (no module
/// dependency), so it lives here for reuse by SakeData's `RemoteShopDataSource` tests. Networking
/// keeps its own copy because it must not depend on a domain-coupled support package.
///
/// Use within a `@Suite(.serialized)` — it relies on process-global stub state.
/// `nonisolated(unsafe)` is justified: tests run serialized, so there is no concurrent access.
public class URLProtocolStub: URLProtocol {
    private struct Stub {
        let data: Data?
        let response: URLResponse?
        let error: (any Error)?
    }

    private nonisolated(unsafe) static var stub: Stub?

    public static func setStub(data: Data? = nil, response: URLResponse? = nil, error: (any Error)? = nil) {
        stub = Stub(data: data, response: response, error: error)
    }

    public static func reset() {
        stub = nil
    }

    override public class func canInit(with _: URLRequest) -> Bool {
        true
    }

    override public class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override public func startLoading() {
        guard let stub = Self.stub else {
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

    override public func stopLoading() {}
}
