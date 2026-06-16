# 02 — Data Contract

Source of truth for the shop payload. Canonical sample: [`data/shops.sample.json`](data/shops.sample.json)
(the brief's 10 shops). Fetched remotely with a bundled fallback (ADR-0002).

## Wire schema (per shop)
| JSON field | Type | Notes |
|---|---|---|
| `name` | string | required, non-empty; may be Japanese (CJK) |
| `description` | string | required |
| `picture` | string \| **null** | URL; `null` for *Midori Nagano*; may be `http://`; may be `.webp` or a Bing `th?id=` URL |
| `rating` | number | 0…5, fractional (4.0–4.6 in the sample) |
| `address` | string | required; Japanese, includes a 〒 postal code |
| `coordinates` | **[number, number]** | `[latitude, longitude]` — an **array**, not an object |
| `google_maps_link` | string | required URL |
| `website` | string | URL; may be `http://`; treated as optional |

**There is no `id` field.** Several shops share an identical `address` *and* identical `coordinates`
`[36.648273, 138.18724]`, so identity must be synthesized (below).

## DTO → entity mapping
`ShopDTO` (Decodable, mirrors the wire) → `SakeShop` (domain entity):

| DTO | Entity | Transform |
|---|---|---|
| `name` | `name` | passthrough |
| `description` | `description` | passthrough |
| `picture` | `pictureURL: URL?` | `nil` when null/empty/invalid; **http→https upgrade attempted** |
| `rating` | `rating: Double` | clamp to 0…5 |
| `address` | `address` | passthrough |
| `coordinates` `[lat,lng]` | `coordinate: Coordinate` | decode fixed-length array → `Coordinate(latitude,longitude)` |
| `google_maps_link` | `googleMapsURL: URL` | required |
| `website` | `websiteURL: URL?` | `nil` when absent/invalid; http→https attempted |
| — | `id: String` | **synthesized**: `slug(name) + "-" + lat + "-" + lng` (stable, deterministic) |

## Edge cases (must be tested)
1. **Null picture** (*Midori Nagano*) → `pictureURL == nil` → placeholder, not a broken image.
2. **`coordinates` array** → custom `Decodable` (`[Double]`, length 2) → `Coordinate`; reject other shapes.
3. **No `id`** → synthesized identity; equal for equal name+coords, stable across reloads.
4. **`http://` images & websites** → attempt HTTPS upgrade, then degrade gracefully. **No global ATS
   disable** — a narrowly-scoped exception only if unavoidable, and documented.
5. **`.webp` / Bing `th?id=` images** → the image loader must handle arbitrary content types & hosts.
6. **CJK names/addresses** → never truncate; layout accommodates multi-line Japanese.
7. **Fractional `rating`** → partial-star rendering.

## Validation
The `validate_shop_payload` MCP tool ([`mcp/`](../mcp/README.md)) enforces this contract and returns
structured errors plus a normalized form (synthesized id, coordinate object, preserved nulls). Test
fixtures in `SakeTestSupport` derive from `shops.sample.json`.
