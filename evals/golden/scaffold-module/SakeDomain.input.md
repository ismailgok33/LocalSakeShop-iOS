# Golden input — /scaffold-module SakeDomain

This is the spec the skill receives. The expected output shape is in `SakeDomain.expected.md`.

## Module: SakeDomain
Pure-Swift domain layer. **Depends on: nothing** (no SwiftUI, no URLSession, no other module).

### Public surface
- `struct SakeShop: Identifiable, Equatable, Sendable` — `id` (synthesized, stable), `name`,
  `description`, `pictureURL: URL?`, `rating: Double`, `address: String`, `coordinate: Coordinate`,
  `googleMapsURL: URL`, `websiteURL: URL?`.
- `struct Coordinate: Equatable, Sendable` — `latitude`, `longitude`.
- `protocol SakeShopRepository: Sendable` — `func shops() async throws -> [SakeShop]`.
- `enum SakeError: Error, Equatable` — `offline`, `decoding`, `server(status: Int)`, `unknown`.
- `struct GetSakeShops` use case — `init(repository:)`, `func callAsFunction() async throws -> [SakeShop]`.

### done = these tests
- `test_getSakeShops_whenRepositorySucceeds_returnsShops`
- `test_getSakeShops_whenRepositoryThrows_propagatesSakeError`
- `test_sakeShop_identity_isStableAcrossDecodes`
