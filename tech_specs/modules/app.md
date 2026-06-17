# Module: App (LocalSakeShop)

**Layer:** Composition. **Depends on:** everything — Networking, SakeDomain, SakeData,
ShopListFeature, ShopDetailFeature (DesignSystem transitively). The **only** place where construction
and wiring live (no singletons elsewhere — CLAUDE.md rule 6). The app target exposes **no public API to
consumers**: its types are `internal`; it is the root of the graph, not a library. Project generated
via XcodeGen ([ADR-0007](../adr/0007-xcodegen-project-generation.md)) — `project.yml` is the source of
truth; after any structural change (new file/target/dependency) regenerate the `.xcodeproj` with
`xcodegen generate`.

## Public surface
None. The App is the composition root, not a dependency. All types below are `internal`.

## Composition root — the DI graph it builds
Constructor injection of protocols, assembled top-down, coherent with
[`01-architecture.md`](../01-architecture.md):

```
URLSessionHTTPClient()
  → RemoteShopDataSource(client:baseURL:)        (default Endpoint(path: "shops.json"))
  + BundledShopDataSource()
  → DefaultSakeShopRepository(remote:bundled:cache:)
  → GetSakeShops(repository:)
  → ShopListViewModel(getSakeShops:)
  → ShopDetailViewModel(shop:mapsOpener:webOpener:)   (per selected shop)
```

Internal types:

| Type | Role |
|---|---|
| `AppConfiguration` | holds the remote base `URL` + `Endpoint`; single source of the HTTPS endpoint |
| `CompositionRoot` | `@MainActor`; factories `makeShopListViewModel()` and `makeShopDetailViewModel(for:)` |
| `AppRouter` | `@Observable @MainActor`; owns `[Route]` navigation path; `func showDetail(_:)` |
| `Route` | `enum { case detail(SakeShop) }`; `Hashable` via the shop's synthesized `id` (see below) |
| `RootView` | `NavigationStack(path:)` → list → `.navigationDestination(for: Route.self)` → detail |
| `MapItemMapsOpener` | `MapsOpening` impl; MapKit/UIKit isolated here |
| `SafariWebOpener` | `WebOpening` impl; SafariServices/UIKit isolated here |
| `LocalSakeShopApp` | `@main`; builds the `CompositionRoot` + `AppRouter`, hosts `RootView` |

`Route` is `Hashable` by conforming **in the App** and hashing/comparing the shop's synthesized `id`.
`SakeShop` / `Coordinate` are `Equatable + Sendable` but **not** `Hashable`; the App must **not** change
the domain to add `Hashable` (the domain stays minimal — CLAUDE.md "minimal surface area").

## Remote data source
The remote shops payload is hosted over **HTTPS** (a public gist mirroring the canonical `shops.json`),
configured in `AppConfiguration`. SakeData's bundled copy (read via `Bundle.module`) is the offline
fallback ([ADR-0002](../adr/0002-remote-plus-offline-fallback.md)). Remote ↔ bundled **parity is
intentional**: the same 10 shops, so the offline path is a faithful substitute, not a degraded one.

## Concrete openers (the App's job — see [`shop-detail.md`](shop-detail.md))
ShopDetailFeature owns the `MapsOpening` / `WebOpening` protocols and imports neither MapKit,
SafariServices, nor UIKit. The App provides the impls; both are `Sendable` and present on the main
actor:

- **`MapItemMapsOpener: MapsOpening`** — builds an `MKMapItem` from the `Coordinate` (labelled with the
  shop `name`) and calls `openInMaps`. If Maps cannot open, falls back to opening the Google Maps
  `fallbackURL` in the browser. MapKit/UIKit stay isolated to the App.
- **`SafariWebOpener: WebOpening`** — presents the URL in an in-app `SFSafariViewController` tab; falls
  back to the default browser (`UIApplication.open`) if it cannot present. SafariServices/UIKit stay
  isolated to the App. The website `http→https` upgrade already happens in SakeData's mapper
  ([`02-data-contract.md`](../02-data-contract.md)), so the opener stays dumb.

## ATS posture
Ship **no** `NSAppTransportSecurity` exceptions ([ADR-0007](../adr/0007-xcodegen-project-generation.md),
[ADR-0002](../adr/0002-remote-plus-offline-fallback.md),
[`02-data-contract.md`](../02-data-contract.md)). The only networking is the HTTPS shops fetch. Images
degrade gracefully to a placeholder if a host cannot serve them; websites open in
`SFSafariViewController`, which is not ATS-restricted.

## Navigation
`NavigationStack` + typed `Route`, owned by `AppRouter` (coherent with
[`01-architecture.md`](../01-architecture.md) Navigation). Features expose views and receive their
ViewModel, reporting selection via a closure (`onSelect`) — `ShopListView(viewModel:onSelect:)` — and
stay ignorant of the navigation host. `RootView` translates `onSelect(shop)` into `router.showDetail(shop)`.

## done = these tests
App-target unit tests, Swift Testing (`@Test`, `#expect`/`#require`), named
`test_subject_condition_expectation`:

- `test_compositionRoot_makesShopListViewModel` — vends a non-nil VM in `.loading`.
- `test_compositionRoot_makesShopDetailViewModel_forShop` — exposes the shop's display values.
- `test_appRouter_showDetail_appendsDetailRoute` — path gains `.detail(shop)`.
- `test_route_identity_byShopID` — two routes are equal iff they hold the same shop `id`.
- `test_appConfiguration_remoteURL_isHTTPS` — base URL scheme is `https` and resolves the `shops.json`
  endpoint.
- `test_repository_remoteFailure_fallsBackToBundled_inAppContext` — a failing remote + a real
  `BundledShopDataSource()` returns the 10 bundled shops, proving `Bundle.module` embeds in the app.

Snapshot baselines + the XCUITest main-flow land in **M6**: `LocalSakeShopSnapshotTests` (DesignSystem
components + `ShopDetailView` states) and `LocalSakeShopUITests` (`test_listLoads_tapRow_showsDetail_thenBack`).
The UI test launches with the `--uitests` argument (see `LaunchArgument`), which makes
`CompositionRoot(forceBundledData:)` serve the offline bundled source — a deterministic, network-free
flow. Snapshot baselines are renderer-pinned to the dev simulator (see [ADR-0004](../adr/0004-swift-testing-and-snapshots.md)).

## Test doubles (local — App test target)
- A local **failing `ShopDataSource` stub** (each in its own file, not inline — CLAUDE.md) for the
  fallback test; it always throws so the repository must fall through to `BundledShopDataSource()`.
- Reuse `SakeTestSupport` fixtures (derived from `shops.sample.json`) where helpful.
