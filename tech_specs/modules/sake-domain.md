# Module: SakeDomain

**Layer:** Domain. **Depends on:** nothing (no SwiftUI, no URLSession, no other module). Pure Swift.

## Public surface
- `struct SakeShop: Identifiable, Equatable, Sendable` — `id: String` (synthesized), `name`,
  `description`, `pictureURL: URL?`, `rating: Double`, `address: String`, `coordinate: Coordinate`,
  `googleMapsURL: URL`, `websiteURL: URL?`. Static `synthesizedID(name:coordinate:) -> String` owns
  the identity rule (keeps letters of any script, so CJK names survive; appends the coordinate).
- `struct Coordinate: Equatable, Sendable` — `latitude: Double`, `longitude: Double`.
- `protocol SakeShopRepository: Sendable` — `func shops() async throws -> [SakeShop]`.
- `enum SakeError: Error, Equatable, Sendable` — `offline`, `decoding`, `server(status: Int)`, `unknown`.
- `struct GetSakeShops: Sendable` — `init(repository: SakeShopRepository)`,
  `func callAsFunction() async throws -> [SakeShop]`.

## Behavior
- `GetSakeShops` returns the repository's shops unchanged (a seam for future sorting/filtering).
- Identity is synthesized deterministically from name + coordinate (data has no `id`); equal inputs →
  equal id, stable across reloads.

## done = these tests
- `test_getSakeShops_whenRepositorySucceeds_returnsShops`
- `test_getSakeShops_whenRepositoryThrows_propagatesSakeError`
- `test_synthesizedID_isDeterministicAndNameBearing` — domain owns identity synthesis; cross-decode
  stability is verified in SakeData.

## Test double
- `StubSakeShopRepository` — a dedicated double in `Tests/SakeDomainTests/Doubles/` (call spy +
  stubbable result/error). SakeDomain's own tests use a local double rather than the shared
  `SakeTestSupport` to avoid a package cycle (SakeTestSupport itself depends on SakeDomain). The shared
  `MockSakeShopRepository` lives in `SakeTestSupport` for downstream consumers (SakeData, features).
