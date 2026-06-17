# KMP rendering of SakeDomain (+ data DTO/mapper)

The `tech_specs/` are platform-agnostic; iOS is one rendering. This `:shared` module renders the
**SakeDomain** contract and the **data contract** to Kotlin / Kotlin Multiplatform — the Swift and Kotlin
sources are two renderings of one spec, not a port. The Swift↔Kotlin mapping table lives in
[`../tech_specs/cross-platform/kmp-rendering.md`](../tech_specs/cross-platform/kmp-rendering.md).

## Layout
- `shared/src/commonMain/kotlin/com/localsakeshop/shared/domain/` — entities (`SakeShop`, `Coordinate`),
  error taxonomy (`SakeError`), repository interface, and the `GetSakeShops` use case.
  **Pure Kotlin, zero dependencies** — the dependency rule holds exactly as in Swift's SakeDomain.
- `shared/src/commonMain/kotlin/com/localsakeshop/shared/data/` — `ShopDTO` (kotlinx.serialization) +
  `ShopMapper` (synthesized id, `[lat,lng]` array, http→https, rating clamp).

## Verifying it compiles
The pure-domain layer is compile-verified with the Kotlin compiler alone — no Gradle or Android SDK:

```bash
kotlinc shared/src/commonMain/kotlin/com/localsakeshop/shared/domain/*.kt -d /tmp/sake-domain.jar
```

The data layer adds `kotlinx.serialization`; the full module (JVM + iOS targets) builds with
`./gradlew :shared:build` once a Gradle wrapper is added. Standing up the complete Android/KMP app from
these specs is the roadmap item — this module is the evidence that the architecture re-renders cleanly.
