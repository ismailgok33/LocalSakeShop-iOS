# 00 — Product Requirements

LocalSakeShop lets a user browse local sake shops and view a shop's details. Requirements use **EARS**
(Easy Approach to Requirements Syntax); each has acceptance criteria and the tests that prove it.
Platform-agnostic — iOS is one rendering (see [`cross-platform/kmp-rendering.md`](cross-platform/kmp-rendering.md)).

## Actors & data
- **User** — browses shops.
- **Shop data** — a JSON array supplied with the brief, fetched remotely with a bundled offline
  fallback (ADR-0002, [`02-data-contract.md`](02-data-contract.md)).

## Requirements

### R1 — Shop list
- **R1.1 (Ubiquitous)** The system shall display a list of all sake shops from the data source.
- **R1.2 (Ubiquitous)** Each list row shall show the shop's name, address, and star rating.
- **R1.3 (Event)** When the user taps a row, the system shall navigate to that shop's detail screen.
- **R1.4 (State)** While the list is loading, the system shall show a loading state.
- **R1.5 (Unwanted)** If the list fails to load, the system shall show an error state with a Retry action.
- **R1.6 (Unwanted)** If the data source returns zero shops, the system shall show an empty state.
- **R1.7 (Optional)** The user may pull down on the list to refresh it; the current list stays visible while it refreshes (no flip to the loading state).
- **R1.8 (Optional)** The user may search the list by shop **name or address**; matching is case- and diacritic-insensitive (CJK- and romaji-safe). When no shop matches, the system shall show a "no results" state (distinct from the no-data empty state R1.6).
- **R1.9 (Optional)** The user may sort the list — by **rating** (highest first) or **name** (A–Z) — defaulting to the data's original order.

*Acceptance (R1.2):* Given the sample data, when the list renders, then each row shows name + address +
a star rating matching the shop's `rating`.
*Acceptance (R1.8/R1.9):* Given the loaded shops, when the user types a query, then only shops whose name
or address contains it (case/diacritic-insensitive) show — or a "no results" state if none; when the user
picks a sort, the visible shops reorder accordingly (rating ties broken by name, for determinism).
*done (R1.8/R1.9):* `test_shopListViewModel_search_filtersByNameAndAddress`,
`test_shopListViewModel_search_caseAndDiacriticInsensitive`, `test_shopListViewModel_search_noMatch_isEmpty`,
`test_shopListViewModel_sort_byRatingHighToLow`, `test_shopListViewModel_sort_byName`.
*done =* `test_shopList_rendersNameAddressRating`, `test_shopList_tapRow_navigatesToDetail`,
`test_shopListViewModel_loadSuccess_setsLoaded`, `test_shopListViewModel_loadFailure_setsError`,
`test_shopListViewModel_loadEmpty_setsEmpty`.

### R2 — Shop detail
- **R2.1 (Ubiquitous)** The detail screen shall show the shop's name, picture, description, star rating, and address.
- **R2.2 (Event)** When the user taps the address, the system shall open it in a maps app (browser fallback).
- **R2.3 (Event)** When the user taps the website action, the system shall open the website in an in-app browser tab (default-browser fallback).
- **R2.4 (Unwanted)** If the shop has no picture (`null`), the system shall show a calm "no photo" placeholder — not an error, not a broken image.
- **R2.5 (Unwanted)** If an image/website URL is `http://`, the system shall attempt an HTTPS upgrade and degrade gracefully (no global ATS disable — see [`02-data-contract.md`](02-data-contract.md)).
- **R2.6 (Unwanted)** If the shop has a picture URL that fails to load (404 / unreachable), the system shall show a *retryable* error state — distinct from the no-picture placeholder (R2.4) — with one automatic retry for transient failures, consistent with the app's error + Retry philosophy (R1.5).

*Acceptance (R2.2):* Given a shop with coordinates, when the user taps the address, then a maps app opens
at those coordinates; if unavailable, the `google_maps_link` opens in the browser.
*Acceptance (R2.6):* `RemoteImageView.resolvedPhase` resolves a persistent failure to `.failed` (after
one auto-retry) and a transient one to `.loaded`, and a fresh resolve after a failure re-invokes the
loader — all unit-tested (`ImageLoadPhaseTests`). The failed state presents a Retry control whose tap
re-runs that load path; its appearance-driven UI is excluded from snapshots (ADR-0004) and shares the
snapshot-verified placeholder structure of the empty state.
*done =* `test_detail_rendersAllFields`, `test_detail_nilPicture_showsPlaceholder`,
`test_addressLink_buildsMapItemFromCoordinates`, `test_websiteButton_opensSafariTab`.

### R3 — Resilience & data (local-first / stale-while-revalidate — [ADR-0008](adr/0008-data-layer-tiers.md))
- **R3.1 (Event)** When a remote fetch succeeds, the system shall persist the result to local storage that survives relaunch, for offline use.
- **R3.2 (State)** While a persisted fetch exists, on launch the system shall show it immediately and refresh in the background; the refreshed data lands on the next query (pull-to-refresh, R1.7), not pushed live.
- **R3.3 (Unwanted)** If nothing is persisted yet (first run), the system shall seed from the bundled data, show it immediately, and persist it for the next launch.
- **R3.4 (Unwanted)** If the remote fetch fails while persisted (or bundled-seed) data is already shown, the system shall keep showing it without surfacing an error.
- **R3.5 (Ubiquitous)** The system shall map all transport/decoding failures to a user-facing error with a localized message — surfaced only on a genuine cold failure (no in-memory cache, no persisted data, and the bundled read also fails).

*Acceptance (R3.1/R3.2):* Given a successful fetch, when the app is relaunched, then the list shows that
exact fetch immediately (not the bundled seed), while a background refresh writes any newer data back to
disk for the next query — closing Tier 0's "cold-start shows the seed" gap. Persistence policy and the
pull-vs-observe rationale: [ADR-0008](adr/0008-data-layer-tiers.md).

*done =* `test_localShopDataSource_saveThenLoad_roundTripsShops`,
`test_repository_persistedPresent_servesImmediatelyThenRevalidatesToFresh`,
`test_repository_firstRun_noPersisted_seedsFromBundledAndPersists`,
`test_repository_remoteFailureWithPersisted_returnsPersisted_andDoesNotThrow`,
`test_errorMapping_coversTransportAndDecoding`, `test_repository_remoteFailure_fallsBackToBundled_inAppContext`.

### R4 — Accessibility & localization
- **R4.1 (Ubiquitous)** Every interactive element shall have an accessibility label.
- **R4.2 (Ubiquitous)** A star rating shall be announced as "N out of 5 stars".
- **R4.3 (Ubiquitous)** All UI shall support Dynamic Type to accessibility XXL without truncation, including CJK text.
- **R4.4 (Ubiquitous)** All user-facing strings shall come from the String Catalog (EN + JA).

*done =* `test_starRating_accessibilityLabel`, snapshot tests at XXL, lint check for hardcoded strings.

## Grading-coverage matrix
| Brief criterion | Satisfied by | Where |
|---|---|---|
| MVVM in modular architecture | multi-package SPM + `@Observable` ViewModels | R1, R2 · `01-architecture.md` |
| SOLID / DI | protocol-per-dependency, constructor injection, composition root | `01-architecture.md` |
| Networking + user-facing errors | Networking package + error taxonomy → `UserFacingError` | R3 |
| No duplication / naming / one-type-per-file / no hardcoding | SwiftLint/Format + tokens + String Catalog | R4 · `CLAUDE.md` |
| Folder structure + reusable views | `Modules/` + DesignSystem | `01-architecture.md` |
| Testing with dedicated mocks | Swift Testing + `SakeTestSupport` | every *done =* list |
| Documentation | DocC + README + ADRs | `tech_specs/` |
| Re-usability for a different API | generic Networking + repository protocols + `/scaffold-module` | `modules/` |
| Cross-platform (Android/KMP) | platform-agnostic specs + KMP rendering | `cross-platform/` |
| AI usage | committed `.claude/` + telemetry + evals | README AI section |
