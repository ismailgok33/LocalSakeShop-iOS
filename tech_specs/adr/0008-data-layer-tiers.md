# ADR-0008 — Data-layer caching tiers (local-first / stale-while-revalidate)

**Status:** Accepted — refines the cache policy of [ADR-0002](0002-remote-plus-offline-fallback.md)
(remote fetch + bundled fallback still stands; only the cache is upgraded).

## Context

ADR-0002 gave us remote fetch + bundled offline fallback, with an in-memory cache (`ShopCache`)
warming transient remote failures. That policy — call it **Tier 0** — has one user-visible gap: the
in-memory cache is **process-lifetime only**, so on a cold start the app shows the **bundled seed**, not
the **last successful fetch**. A returning user briefly sees stale-but-shipped data even though we
already fetched fresher data last session, and there is no true offline story across launches.

The data is a ~10-item, **read-only, static** list. The question is how much persistence machinery that
justifies. We evaluated three tiers and chose the smallest one that closes the gap.

## Options

| Tier | Policy | Repo contract | Offline across launches | Cold start shows | Cost |
|---|---|---|---|---|---|
| **0** (previous) | remote → in-memory cache → bundled | `shops() async throws -> [SakeShop]` (**pull**) | bundled only | bundled seed | shipped |
| **1** (**chosen**) | **local-first / SWR**: persisted disk returned immediately; remote refresh **writes back** to disk (+ in-memory cache); bundled seeds the first run | **same pull** `shops()` | **last fetch**, else bundled | **last successful fetch** | ~1 data source + a persistence DTO + tests |
| **2** (deferred) | offline-first: local store is the **SSOT**; repo exposes `observe()` / `AsyncStream`; sync = upsert + **delete** reconciliation + background refresh | **pull → observe** (contract change) | full, reconciled | live, reconciled | ripples into the use case, **every** ViewModel, mocks, composition root, **and the KMP spec** |

## Decision

Adopt **Tier 1 — local-first / stale-while-revalidate (SWR).**

A disk-backed `LocalShopDataSource` persists the mapped shops as a **single JSON file in `Caches/`**.
`DefaultSakeShopRepository`'s `shops()` becomes:

1. **In-memory cache** (`ShopCache`) → if warm, return immediately;
2. **disk** (`LocalShopDataSource`) → if present, warm the in-memory cache and return immediately — this
   is the Tier-0 gap closed: a returning user sees the **last successful fetch** instantly, offline;
3. **first run** (nothing persisted) → seed from the **bundled** snapshot, persist it (so the *next*
   launch is instant and offline-capable), and return;
4. in every case, fire a **fire-and-forget remote refresh** that maps the response and **writes it back**
   to disk + the in-memory cache;
5. on a remote failure **with** data already served, keep the served data — **no throw** (the user
   already has a list; a background refresh failing is silent, per SWR).

The pull contract **`shops() async throws -> [SakeShop]` is unchanged**, so nothing ripples into
`GetSakeShops`, the ViewModels, the composition root, or the KMP rendering. The remote→bundled mapping
to the `SakeError` taxonomy (ADR-0002) is preserved for the genuine cold-failure case (no data anywhere).

### The pull-vs-observe line — why **not** Tier 2

Tier 1's revalidated data lands on the **next** query. Pull-to-refresh already exists (PR #14) and
re-reads the now-fresh disk; the live list is **not pushed** the moment a background refresh completes.
That single property *is* the Tier-1 / Tier-2 boundary:

- A live `observe()` / `AsyncStream` contract is justified only by **mutable**, **multi-device**,
  **real-time**, or **large** data. A read-only ~10-item static list has none of those.
- Tier 2's **delete reconciliation** is unnecessary here: a refresh simply **replaces** the cached list,
  so removed shops fall out naturally (the new snapshot omits them). There is no diff to reconcile.
- Tier 2 changes the repository from **pull** to **observe**, rippling through the use case, **every**
  ViewModel, the mocks, the composition root, and the `cross-platform/kmp-rendering.md` spec — real cost
  for **zero** user-visible benefit on this data.

Right-sizing — and **documenting** Tier 2 with its explicit trigger (mutable / multi-device / real-time /
large) as the scaling path — is the decision, not building Tier 2.

## Alternatives considered

- **Stay at Tier 0.** Rejected: leaves the cold-start-shows-seed gap and offers no last-fetch offline
  story, which the refined resilience requirement (R3) now asks for.
- **SwiftData / Core Data for the local store.** Rejected: a schema, a model container, a migration
  surface, and a context for **one small read-only list** is over-reach. A single JSON file in `Caches/`
  — atomic write, **self-healing** (a missing or corrupt file re-seeds from the bundled snapshot) — is
  right-sized and dependency-free.
- **Persist the domain entity directly (`SakeShop: Codable`).** Rejected to stay consistent with the
  existing layering: (de)serialization lives in the **data** layer (`ShopDTO` is `Decodable`; the domain
  entity is not). SakeData owns an internal `PersistedShop` Codable mirror, so the domain stays free of
  persistence concerns and the cross-platform **domain contract is untouched**. *Cross-platform note:*
  Swift's `Codable` is stdlib, but Kotlin's `kotlinx.serialization` is a **dependency** — keeping
  persistence in the data layer is the portable choice and avoids forcing a serialization dependency
  onto the pure KMP `commonMain` domain.
- **Build Tier 2 now.** Rejected as over-built — see the pull-vs-observe line.

## Consequences

- **True offline + instant cold-start:** a returning user sees the **last successful fetch** immediately,
  refreshed in the background — the Tier-0 gap is closed (R3 refined).
- **No contract ripple:** the pull signature is preserved; ViewModels and the KMP rendering are untouched
  (the Tier-1-vs-2 thesis in code form).
- **`Caches/` is disposable by design:** the OS may evict it; a missing or corrupt file self-heals by
  re-seeding from the bundled snapshot. We never migrate it — there is no schema to migrate.
- **Eventual consistency, by design:** fresh data appears on the **next** read, not live. This is the
  documented Tier-1 limit and the Tier-2 trigger.
- **New public surface in SakeData:** `LocalShopDataSource` + `PersistentShopDataSource`
  (see [`modules/sake-data.md`](../modules/sake-data.md)); `ShopCache` is now the in-memory tier over the
  disk SSOT-lite. A background `Revalidator` actor coalesces the in-flight refresh.
