# Module: SakeData

**Layer:** Data. **Depends on:** SakeDomain, Networking. Implements the domain's repository.

## Public surface
The App composition root only needs to *construct the repository graph* (`HTTPClient →
RemoteShopDataSource + LocalShopDataSource + BundledShopDataSource → DefaultSakeShopRepository`), so only
those types are `public`. `ShopDTO`, `ShopMapper`, `PersistedShop`, `FileStore` and `Revalidator` are
wire/transform/persistence details no consumer references and are kept `internal` (CLAUDE.md "minimal
surface area"); they are exercised via `@testable import` in tests.

- `public protocol ShopDataSource: Sendable` — `func load() async throws -> [SakeShop]`. The DI seam the
  repository composes; public so the composition root can substitute sources.
- `public protocol PersistentShopDataSource: ShopDataSource` — adds `func save(_:) async throws`. A source
  that also persists, so the repository can write a successful remote refresh back to local storage.
- `public struct RemoteShopDataSource: ShopDataSource` — `init(client:baseURL:endpoint:decoder:)`; uses
  `HTTPClient` + `Endpoint` to fetch + decode + map.
- `public struct LocalShopDataSource: PersistentShopDataSource` — disk-backed local store (Tier 1,
  ADR-0008). `public init()` persists to a single JSON file in `Caches/`; `public init(fileURL:)` targets
  a custom location (used by the App's UI-test seam to isolate an ephemeral cache). `load()` throws
  `.empty` when nothing is stored yet; `save(_:)` writes atomically. A package-internal
  `init(fileStore:fileURL:…)` injects a `FileStore` so tests run without the real filesystem.
- `public struct BundledShopDataSource: ShopDataSource` — `public init()` reads the package's bundled
  `shops.json` via `Bundle.module`. (No `bundle:` parameter on the public init: SPM's `Bundle.module`
  is `internal`, so it can't appear in a public default argument; a package-internal `init(bundle:…)`
  serves tests.)
- `public actor ShopCache` — `init(cachedShops:)`; the **in-memory** tier over the disk store — warms
  within-process reads and holds the freshly revalidated list.
- `public struct DefaultSakeShopRepository: SakeShopRepository` — `init(remote:local:bundled:cache:)`;
  the local-first / stale-while-revalidate policy (below).

Internal (not consumer surface):
- `struct ShopDTO: Decodable` — mirrors the wire (see `02-data-contract.md`); custom decoding of
  `coordinates: [Double]` (length 2) and nullable `picture`.
- `enum ShopMapper` — `ShopDTO → SakeShop` (synthesizes id, attempts http→https, clamps rating 0…5).
- `struct PersistedShop: Codable` — the on-disk mirror of `SakeShop` (the domain entity stays free of
  serialization, exactly as `ShopDTO` keeps the wire format out of the domain). `LocalShopDataSource`
  encodes/decodes `[PersistedShop]`.
- `protocol FileStore` + `struct FileManagerStore` — the read/write-`Data`-at-a-`URL` seam and its real
  `FileManager` implementation, so `LocalShopDataSource` is unit-testable without touching disk.
- `actor Revalidator` — coalesces the single in-flight background refresh so an SWR read returns
  immediately while the refresh runs.

## Behavior
- `repository.shops()` — **local-first / stale-while-revalidate** (ADR-0008):
  1. in-memory cache hit → return immediately;
  2. else disk (`local`) hit → warm the cache, return immediately;
  3. else (first run / nothing persisted) → seed from `bundled`, persist it, return;
  4. always fire a fire-and-forget remote refresh that maps + **writes back** to disk + cache;
  5. a remote failure **with** data already served is swallowed (no throw) — the fresh copy simply lands
     on the next query (pull, not push). Only a genuine cold failure (no cache, no disk, bundled also
     fails) maps `HTTPError` / `DecodingError` → `SakeError` and throws.
- DTO decoding handles `picture: null`, `coordinates: [lat,lng]`, and missing `website`.

## done = these tests (URLProtocol stubs + fixtures + an in-memory `FileStore`)
- `test_dto_decodesSamplePayload_includingNullPictureAndCoordinatesArray`
- `test_mapper_synthesizesStableId_andUpgradesHttpToHttps`
- `test_localShopDataSource_saveThenLoad_roundTripsShops`
- `test_localShopDataSource_loadWhenEmpty_throwsEmpty`
- `test_localShopDataSource_loadWhenStoredDataIsCorrupt_throwsError`
- `test_repository_persistedPresent_servesImmediatelyThenRevalidatesToFresh`
- `test_repository_firstRun_noPersisted_seedsFromBundledAndPersists`
- `test_repository_remoteFailureWithPersisted_returnsPersisted_andDoesNotThrow`
- `test_errorMapping_coversTransportAndDecoding`

## Mocks (dedicated files)
- `MockShopDataSource` and `InMemoryFileStore` live in SakeData's **own** test target
  (`Tests/SakeDataTests/Doubles/`), not in `SakeTestSupport`: they reference SakeData-internal symbols
  (`ShopDataSource`, `FileStore`) and `SakeTestSupport` cannot import SakeData without a package cycle
  (SakeData already depends on SakeTestSupport for fixtures).
- Shared `MockSakeShopRepository` + fixtures derived from `shops.sample.json` live in `SakeTestSupport`
  for downstream consumers.
