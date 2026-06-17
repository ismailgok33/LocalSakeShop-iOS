# Module: SakeData

**Layer:** Data. **Depends on:** SakeDomain, Networking. Implements the domain's repository.

## Public surface
The App composition root only needs to *construct the repository graph* (`HTTPClient →
RemoteShopDataSource + BundledShopDataSource → DefaultSakeShopRepository`), so only those types are
`public`. `ShopDTO` and `ShopMapper` are wire/transform details no consumer references and are kept
`internal` (CLAUDE.md "minimal surface area"); they are exercised via `@testable import` in tests.

- `public protocol ShopDataSource: Sendable` — `func load() async throws -> [SakeShop]`. The DI seam the
  repository composes; public so the composition root can substitute sources.
- `public struct RemoteShopDataSource: ShopDataSource` — `init(client:baseURL:endpoint:decoder:)`; uses
  `HTTPClient` + `Endpoint` to fetch + decode + map.
- `public struct BundledShopDataSource: ShopDataSource` — `public init()` reads the package's bundled
  `shops.json` via `Bundle.module`. (No `bundle:` parameter on the public init: SPM's `Bundle.module`
  is `internal`, so it can't appear in a public default argument; a package-internal `init(bundle:…)`
  serves tests.)
- `public actor ShopCache` — `init(cachedShops:)`; stores / loads the last successful `[SakeShop]`.
- `public struct DefaultSakeShopRepository: SakeShopRepository` — `init(remote:bundled:cache:)`; remote
  → cache; on failure cache → bundled.

Internal (not consumer surface):
- `struct ShopDTO: Decodable` — mirrors the wire (see `02-data-contract.md`); custom decoding of
  `coordinates: [Double]` (length 2) and nullable `picture`.
- `enum ShopMapper` — `ShopDTO → SakeShop` (synthesizes id, attempts http→https, clamps rating 0…5).

## Behavior
- `repository.shops()`: try remote; on success write cache and return; on failure return cache if
  present, else bundled. Map `HTTPError` / `DecodingError` → `SakeError`.
- DTO decoding handles `picture: null`, `coordinates: [lat,lng]`, and missing `website`.

## done = these tests (URLProtocol stubs + fixtures)
- `test_dto_decodesSamplePayload_includingNullPictureAndCoordinatesArray`
- `test_mapper_synthesizesStableId_andUpgradesHttpToHttps`
- `test_repository_remoteSuccess_returnsAndCaches`
- `test_repository_remoteFailure_fallsBackToCache_thenBundled`
- `test_errorMapping_coversTransportAndDecoding`

## Mocks (SakeTestSupport)
- `MockShopDataSource`; shared `MockSakeShopRepository`; fixtures derived from `shops.sample.json`.
