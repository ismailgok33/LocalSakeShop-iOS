# 01 — Architecture

Multi-package SPM (ADR-0003) with Clean layers + MVVM. The app target is a thin composition root; all
logic lives in local packages under `Modules/`. Platform-agnostic — see
[`cross-platform/kmp-rendering.md`](cross-platform/kmp-rendering.md).

## Module graph
```mermaid
graph TD
  App[App: LocalSakeShop] --> ShopList[ShopListFeature]
  App --> ShopDetail[ShopDetailFeature]
  App --> DesignSystem
  App --> SakeData
  ShopList --> SakeDomain
  ShopList --> DesignSystem
  ShopDetail --> SakeDomain
  ShopDetail --> DesignSystem
  SakeData --> SakeDomain
  SakeData --> Networking
  SakeDomain -.->|"pure Swift — no deps"| nothing(( ))
```

## The dependency rule (inward-pointing)
`Features → SakeDomain ← SakeData → Networking`; `Features → DesignSystem`; `App → everything`.
- `SakeDomain` imports **no framework** (no SwiftUI, no URLSession) and **no other module**.
- **No feature imports another feature**; cross-feature needs go through `SakeDomain`.
- Enforced by package boundaries (a violating import won't compile) + `CLAUDE.md` + `/ios-review`.

## Layers
| Layer | Packages | Responsibility |
|---|---|---|
| Domain | `SakeDomain` | entities, repository protocols, use cases — pure Swift |
| Data | `SakeData`, `Networking` | DTOs, mappers, data sources, repository impl, generic HTTP client |
| Presentation | `ShopListFeature`, `ShopDetailFeature` | `@Observable @MainActor` ViewModels + SwiftUI views |
| Design | `DesignSystem` | tokens + reusable components, sake-agnostic |
| Composition | `App` | DI container, navigation, bundled JSON, ATS config |
| Test support | `SakeTestSupport` | shared fixtures + dedicated mocks (test-only) |

## Dependency injection
Constructor injection of protocols. The App composition root builds the graph:
`HTTPClient → RemoteShopDataSource + BundledShopDataSource → SakeShopRepository → GetSakeShops → ViewModels`.
No singletons outside the composition root.

## Navigation
`NavigationStack` driven by a typed `Route` enum (e.g. `.detail(SakeShop)`), owned by an App-level
router. Features expose views and receive their ViewModel; they do not know the navigation host.

## State
Per async screen: `enum ViewState { case loading, loaded(T), empty, error(UserFacingError) }`. Every
screen renders **loading**, **empty**, and **error + Retry** surfaces.

## Error taxonomy
- `Networking` emits `HTTPError` (transport/status).
- `SakeData` maps `HTTPError` / `DecodingError` → `SakeError` (domain): `offline`, `decoding`,
  `server(status:)`, `unknown`.
- Presentation maps `SakeError` → `UserFacingError` (localized message + retry).
- **No raw error reaches the UI.**
