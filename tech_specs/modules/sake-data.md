# Module: SakeData

**Layer:** Data. **Depends on:** SakeDomain, Networking. Implements the domain's repository.

## Public surface
- `struct ShopDTO: Decodable` — mirrors the wire (see `02-data-contract.md`); custom decoding of
  `coordinates: [Double]` (length 2) and nullable `picture`.
- `enum ShopMapper` — `ShopDTO → SakeShop` (synthesizes id, attempts http→https, clamps rating 0…5).
- `protocol ShopDataSource: Sendable` — `func load() async throws -> [SakeShop]`.
- `struct RemoteShopDataSource: ShopDataSource` — uses `HTTPClient` + `Endpoint`.
- `struct BundledShopDataSource: ShopDataSource` — reads the bundled `shops.json`.
- `actor ShopCache` — stores / loads the last successful `[SakeShop]`.
- `struct DefaultSakeShopRepository: SakeShopRepository` — remote → cache; on failure cache → bundled.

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
