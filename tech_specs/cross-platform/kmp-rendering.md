# Cross-platform — KMP rendering of SakeDomain

The `tech_specs/` are platform-agnostic; iOS is one rendering. This document renders the **SakeDomain**
contract ([`../modules/sake-domain.md`](../modules/sake-domain.md)) to **Kotlin / Kotlin Multiplatform**
to satisfy the brief's requirement — *"be ready to generate the same solution for different platforms
like Android natively or KMP."* The Swift and Kotlin sources are two renderings of one spec, not a port.

## Swift ↔ Kotlin mapping
| Spec concept | Swift (iOS) | Kotlin (KMP) |
|---|---|---|
| Entity | `struct SakeShop: Identifiable, Equatable, Sendable` | `data class SakeShop` |
| Value object | `struct Coordinate: Equatable, Sendable` | `data class Coordinate` |
| Repository | `protocol SakeShopRepository: Sendable` | `interface SakeShopRepository` |
| Error | `enum SakeError: Error` | `sealed class SakeError : Exception()` |
| Use case | `struct GetSakeShops` + `callAsFunction` | `class GetSakeShops` + `operator fun invoke` |
| Async | `func … async throws` | `suspend fun …` |
| Optional URL | `URL?` | `String?` (or Ktor `Url?`) |
| DI | constructor injection | constructor injection |
| DTO | `struct ShopDTO: Decodable` | `@Serializable data class ShopDTO` |
| Wire→entity map | `enum ShopMapper` | `object ShopMapper` |
| JSON decode | `JSONDecoder` | `kotlinx.serialization` |
| `coordinates` `[lat,lng]` | custom `Decodable` → `Coordinate` | `List<Double>` → `Coordinate` |

## Kotlin rendering (`commonMain`)
The real module lives in [`../../kmp/`](../../kmp/) — `domain/` (entities, error, repository, use case)
and `data/` (`ShopDTO` + `ShopMapper`), **compile-verified** with `kotlinc` (the domain alone, and the
domain + data together with the kotlinx.serialization plugin). The illustrative core:
```kotlin
data class Coordinate(val latitude: Double, val longitude: Double)

data class SakeShop(
    val id: String,            // synthesized — the source has no id
    val name: String,
    val description: String,
    val pictureUrl: String?,   // null for "Midori Nagano"
    val rating: Double,
    val address: String,
    val coordinate: Coordinate,
    val googleMapsUrl: String,
    val websiteUrl: String?,
)

sealed class SakeError : Exception() {
    data object Offline : SakeError()
    data object Decoding : SakeError()
    data class Server(val status: Int) : SakeError()
    data object Unknown : SakeError()
}

interface SakeShopRepository {
    suspend fun shops(): List<SakeShop>
}

class GetSakeShops(private val repository: SakeShopRepository) {
    suspend operator fun invoke(): List<SakeShop> = repository.shops()
}
```

## What this proves
- The **dependency rule** is identical: `commonMain` domain has zero platform/framework imports, exactly
  like SakeDomain importing neither SwiftUI nor URLSession.
- The **data-contract** edge cases survive translation: `pictureUrl: String?` (null), synthesized `id`,
  `Coordinate` from a `[lat,lng]` array.
- The split is by spec, so a Compose `ShopListScreen` consumes `GetSakeShops` exactly as SwiftUI's
  `ShopListViewModel` does. Data/Networking render with Ktor + kotlinx.serialization.
- **Re-theming** to Material (ADR-0001) is a DesignSystem-token swap, not an architecture change.

## Compile-verified — and what's next
The `:shared` domain **and** data layers **compile** with `kotlinc` (see
[`../../kmp/README.md`](../../kmp/README.md)); the kotlinx.serialization plugin code-generates
`ShopDTO$$serializer`, so the *data contract* round-trips — not merely the types. The full Gradle build
(JVM + iOS targets) and a Compose `ShopListScreen` consuming `GetSakeShops` are the roadmap: standing up
the complete Android/KMP app from these same specs. The evidence here is that the architecture re-renders
cleanly, exactly as ADR-0001's token strategy promised for a Material re-theme.
