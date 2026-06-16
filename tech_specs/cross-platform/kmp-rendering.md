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

## Kotlin rendering (`commonMain`)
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

## Not built here
A compiling KMP module is out of scope for a 3-day iOS submission; this rendering + mapping table is the
evidence. The roadmap includes standing up an actual `:shared` KMP module generated from these specs.
