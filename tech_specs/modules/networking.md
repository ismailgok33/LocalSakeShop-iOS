# Module: Networking

**Layer:** Data (generic). **Depends on:** Foundation only. No domain knowledge — reusable for any API.

## Public surface
- `protocol HTTPClient: Sendable` — `func send(_ request: HTTPRequest) async throws -> HTTPResponse`.
- `enum HTTPMethod: String, Sendable` — `get` / `post` / `put` / `delete`.
- `struct HTTPRequest: Sendable` — `method: HTTPMethod`, url, headers, body (value type).
- `struct HTTPResponse: Sendable` — status, data, headers.
- `struct Endpoint` — builds an `HTTPRequest` from path / method / query (typed).
- `enum HTTPError: Error, Equatable` — `offline`, `timeout`, `status(Int)`, `invalidRequest`, `invalidResponse`, `transport`.
- `struct URLSessionHTTPClient: HTTPClient` — `init(session: URLSession = .shared)`.

## Behavior
- Maps `URLError` → `HTTPError` (`.notConnectedToInternet` → `.offline`, `.timedOut` → `.timeout`).
- Non-2xx → `.status(code)`; non-HTTP response → `.invalidResponse`.
- No domain types leak in or out — "point it at a new endpoint" works unchanged.

## done = these tests (URLProtocol stubs)
- `test_send_2xx_returnsResponse`
- `test_send_non2xx_throwsStatus`
- `test_send_offline_throwsOffline`
- `test_send_timeout_throwsTimeout`
- `test_endpoint_buildsRequestWithQueryAndHeaders`

## Test doubles
- `URLProtocolStub` — stubs `URLSession` for `URLSessionHTTPClient` tests. Networking keeps a **local**
  copy (it must not depend on the domain-coupled `SakeTestSupport`); `SakeTestSupport` ships a reusable
  copy for SakeData's `RemoteShopDataSource` tests.
- A `MockHTTPClient` (stub conforming to `HTTPClient`) can live in `SakeTestSupport` if a consumer needs
  to fake the client directly; SakeData currently tests through `URLProtocolStub`, so it isn't built yet.
