# LocalSakeShop

A native **SwiftUI** app — browse local sake shops (list → detail) — built through a documented,
**spec-driven agentic pipeline that is itself the deliverable**. The app is generated *from*
[`tech_specs/`](tech_specs/) and kept coherent *with* them; the [`.claude/`](.claude/) tooling, golden
[`evals/`](evals/), and a typed [`mcp/`](mcp/) tool are committed as graded evidence.

> **Toolchain:** Swift 6 (Xcode 16+, developed on Xcode 26.5) · deployment **iOS 17 / macOS 14** · strict
> concurrency on. Open `LocalSakeShop.xcodeproj` and Run — no setup tool required.

| Shop list | Shop detail | 日本語 list | 日本語 detail |
|:---:|:---:|:---:|:---:|
| ![list](docs/media/01-list.png) | ![detail](docs/media/02-detail.png) | ![ja-list](docs/media/03-ja-list.png) | ![ja-detail](docs/media/04-ja-detail.png) |

The detail photo above is a real `.webp` loaded over the network — one of the data-contract edge cases
(`null` pictures, `http://` images, a `[lat,lng]` array with no `id`, mixed-scheme websites, CJK text).

---

## What's here

- **Clean multi-package SPM architecture** — 7 local modules under [`Modules/`](Modules/) with an
  inward-pointing dependency rule enforced by package boundaries; the App target is a thin composition root.
- **A real networking layer with user-facing errors** — generic async `HTTPClient`; transport/decoding
  failures map through a domain `SakeError` taxonomy to a localized `UserFacingError` with retry. No raw
  error reaches the UI. **Local-first / stale-while-revalidate** caching (ADR-0008): the last successful
  fetch is persisted and shown instantly on the next launch, refreshed in the background, with a bundled
  snapshot seeding the first run — true offline, no contract change.
- **69 tests** — 49 package unit tests (Swift Testing) + 20 app-target tests (6 unit, 12 snapshot, 2
  XCUITest); **CI green on Xcode 16**.
- **Localized (EN + JA)** and **accessibility-audited** — Dynamic Type to accessibility XXL with CJK
  no-truncation, "N out of 5 stars", combined row labels.
- **Cross-platform proof** — a **compile-verified** Kotlin/KMP rendering of the domain + data layer.
- **The agentic pipeline** — 8 skills, 5 subagents, a workflow, golden-set evals with an LLM-as-judge, a
  typed MCP tool, and **evidence-gated git hooks + CI**.

---

## Features — the brief, point by point

| Requirement (from the assignment) | ✓ | Where |
|---|:--:|---|
| **List** — every shop from the JSON, each with **name, address, star rating** | ✅ | `ShopListView` + `ShopRowView` |
| **Tap a row → that shop's detail** | ✅ | typed `NavigationStack` router |
| Detail — **shop name** | ✅ | `ShopDetailView` |
| Detail — **picture** (`null`-safe placeholder) | ✅ | `RemoteImageView` |
| Detail — **brief description** | ✅ | `ShopDetailView` |
| Detail — **rating in stars** | ✅ | `StarRatingView` |
| Detail — **address, clickable → Maps** (URL fallback) | ✅ | `AddressLink` → `MapItemMapsOpener` (`MKMapItem`) |
| Detail — **website → browser / custom tab** | ✅ | `WebsiteButton` → `SafariWebOpener` (`SFSafariViewController`) |
| **JSON-supplied data** | ✅ | bundled `shops.json` (the brief's 10 shops) + remote fetch |
| **SwiftUI, no UIKit in features** | ✅ | UIKit only in injected Maps/Safari adapters, kept out of the feature layer |

**Beyond the brief:** search (name + address) and sort (rating / name); local-first / stale-while-revalidate
offline cache (ADR-0008); EN + JA localization; accessibility to Dynamic Type XXL with CJK no-truncation;
snapshot + UI tests; the AI-DLC pipeline + an advisory visual eval (ADR-0009).

---

## Quick start

```bash
git clone <repo> && cd LocalSakeShop
git config core.hooksPath .githooks          # enable the review gates (once per clone)
open LocalSakeShop.xcodeproj                  # select the LocalSakeShop scheme → Run (iPhone 17)
```

- **Dependencies** — **none at runtime** (pure SwiftUI + Foundation; no third-party package ships in the
  app). Test-only: [`swift-snapshot-testing`](https://github.com/pointfreeco/swift-snapshot-testing).
  Optional dev tool: XcodeGen (regenerate `.xcodeproj` from `project.yml`). Toolchain: Swift 6 · Xcode 16+
  (developed on 26.5) · iOS 17 / macOS 14.
- **No project-generation step needed** — the `.xcodeproj` is committed (ADR-0007). To regenerate it after
  structural changes: `brew install xcodegen && xcodegen generate` (the source of truth is
  [`project.yml`](project.yml)).
- **Data** is fetched over HTTPS from a public gist mirroring the brief's payload, with the bundled
  `shops.json` as the offline fallback (ADR-0002) — so the app works with or without the network.
- **Tests:**
  ```bash
  swift test --package-path Modules/SakeData                              # any package, fast inner loop
  xcodebuild test -scheme LocalSakeShop \
    -destination 'platform=iOS Simulator,name=iPhone 17'                  # app: unit + snapshot + UI
  swiftformat . && swiftlint --strict                                     # quality gates
  ```
- **API docs (DocC):** `xcodebuild docbuild -scheme LocalSakeShop -destination 'platform=iOS Simulator,name=iPhone 17'`
  — the modules are DocC-commented and `SakeDomain` ships a `.docc` landing catalog (kept
  dependency-free, so no docc-plugin is added to the domain).

---

## Architecture

Multi-package SPM (ADR-0003), Clean layers + MVVM. Dependencies point **inward** toward the pure domain;
a violating import doesn't compile.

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

| Layer | Packages | Responsibility |
|---|---|---|
| Domain | `SakeDomain` | entities, repository protocols, use cases — **imports no framework, no other module** |
| Data | `SakeData`, `Networking` | DTOs, mappers, remote + disk + bundled sources, repository (local-first / stale-while-revalidate — ADR-0008), generic HTTP |
| Presentation | `ShopListFeature`, `ShopDetailFeature` | `@Observable @MainActor` ViewModels + SwiftUI views driving a `ViewState` |
| Design | `DesignSystem` | tokens (spacing/type/colour/radius) + reusable components, sake-agnostic |
| Composition | App (`LocalSakeShop`) | DI container, typed `NavigationStack` router, bundled JSON, concrete Maps/Safari openers |
| Test support | `SakeTestSupport` | shared fixtures + dedicated mocks (test-only) |

Full detail: [`tech_specs/01-architecture.md`](tech_specs/01-architecture.md). Each async screen drives a
`ViewState { loading / loaded / empty / error(UserFacingError) }` with a loading, empty, and error+Retry
surface — no silent failure, no infinite spinner.

---

## Testing & coverage

**69 tests.** Swift Testing for units, swift-snapshot-testing for views (the only third-party dep,
test-only), XCUITest for the main flow (ADR-0004).

| Target | Count | What it covers |
|---|:--:|---|
| `Networking` | 5 | `URLSessionHTTPClient` transport + status/error mapping (URLProtocol stubs) |
| `SakeDomain` | 3 | `GetSakeShops`, synthesized identity |
| `SakeData` | 18 | DTO decoding, mapper edge cases, repository local-first SWR + remote→cache→bundled fallback |
| `DesignSystem` | 7 | `StarRating` math + accessibility label, `ImageLoadPhase` load/retry resolution |
| `ShopListFeature` / `ShopDetailFeature` | 10 / 6 | ViewModel state transitions, list search + sort, opener side-effects (spies) |
| `LocalSakeShopTests` | 6 | composition root, typed router, config, bundled-fallback-in-app |
| `LocalSakeShopSnapshotTests` | 12 | component + detail baselines, incl. Dynamic-Type XXL (CJK no-truncation) |
| `LocalSakeShopUITests` | 2 | list → detail → back (deterministic via a `--uitests` bundled-data launch arg) |

| Brief criterion | Satisfied by |
|---|---|
| MVVM in a modular architecture | multi-package SPM + `@Observable` ViewModels |
| SOLID / DI | protocol-per-dependency, constructor injection, single composition root |
| Networking + user-facing errors | `Networking` + `HTTPError`→`SakeError`→`UserFacingError` taxonomy |
| Reusable components / no duplication | `DesignSystem` tokens + components; SwiftLint/Format |
| Testing with dedicated mocks | Swift Testing + `SakeTestSupport` (mocks in their own files) |
| Re-usability for a different API | generic `Networking` + repository protocols + `/scaffold-module` |
| Cross-platform (Android/KMP) | platform-agnostic specs + a compile-verified KMP rendering |
| Documentation / AI usage | this README, `tech_specs/`, ADRs, the committed `.claude/` pipeline |

---

## Accessibility & localization

Audited, not assumed — full checklist in [`tech_specs/accessibility.md`](tech_specs/accessibility.md):

- **VoiceOver** — every interactive element labelled; rows combine name + address + rating; ratings read
  "N out of 5 stars".
- **Dynamic Type to accessibility XXL without truncation, including CJK** — proven by committed snapshot
  baselines at `.accessibility5` (a Japanese shop name wraps to 2 lines, the 〒 address to 3, rating intact).
- **Localization (R4.4)** — per-module String Catalogs (`Localizable.xcstrings`) with Japanese, resolved
  via `bundle: .module`; the app declares its languages with an `InfoPlist.xcstrings`. Verified on device
  in Japanese (screenshots above). Shop name/description/address are data and stay as-is.

---

## The AI-DLC pipeline — the showcase

The app was built *through* a committed pipeline, not just *with* an assistant. Six phases:

**Govern** (CLAUDE.md constitution + spec-first coherence rule, hooks, lint/format) → **Specify**
(`tech_specs/`, human gate) → **Decompose** (per-module contracts) → **Construct** (TDD per module,
fanned out by subagents) → **Verify** (`/eval` + reviews + CI) → **Document** (`/sync-readme`).

### Tooling (all version-controlled prompts)
- **8 skills** ([`.claude/skills/`](.claude/skills/)): `/spec`, `/scaffold-module`, `/tdd`, `/ios-review`,
  `/pre-commit-review`, `/eval`, `/sync-readme`, `/visual-eval`.
- **5 subagents** ([`.claude/agents/`](.claude/agents/)): `ios-architect`, `swift-module-builder`,
  `swiftui-component-builder`, `test-author`, `swift-reviewer` (system-prompt personas).
- **1 workflow** ([`.claude/workflows/build-modules.mjs`](.claude/workflows/)) — pipelines modules through
  spec → tests-first → implement → lint/build/test → adversarial-verify, in dependency tiers.
- **Prompt lifecycle** — skills/agents *are* the prompt templates; `$ARGUMENTS` injection, system/user
  role separation, specs as the single source of truth. See
  [`tech_specs/ai-dlc/prompt-strategy.md`](tech_specs/ai-dlc/prompt-strategy.md).

### Reliability engineering (what makes it more than "ran an agent")

**Evals — metrics, not vibes.** A golden set + LLM-as-judge rubric scores generated code against
CLAUDE.md ([`evals/`](evals/)). Latest run of the `scaffold-module` suite:

> **scaffold-module · SakeDomain → aggregate 0.90 / threshold 0.85 → PASS.** The judge caught a *real*
> defect — the scaffold followed the golden's "use the SakeTestSupport mock" literally and produced a
> cyclic `SakeDomain↔SakeTestSupport` package dependency that the hand-finished M2 build avoided with a
> local stub (criterion 1 → 0.5). Result: [`evals/results/scaffold-module.SakeDomain.json`](evals/results/scaffold-module.SakeDomain.json).
> That an eval *discriminates* quality (rather than rubber-stamping 1.0) is the point.

**Visual eval — a second, *vision* judge ([ADR-0009](tech_specs/adr/0009-visual-eval.md)).** The `visual`
suite scores the committed snapshot baselines against per-view *intent* (required elements present, no CJK
truncation, correct rating + state surface), reusing the same golden / rubric / threshold / schema
machinery. It **complements** the deterministic pixel snapshots — pixel-diff asks "did it change?", this
asks "is it right?", over the *same* images — and closes the "snapshots don't run in CI" gap portably. It
is **advisory and dormant**: it never blocks a merge, and a re-recorded baseline that truncated would fail
its no-truncation blocker (which pixel-diff waves through). Results:
[`evals/results/visual.*.json`](evals/results/).

**Structured telemetry.** Per-subagent traces captured this build (M5–M8; tokens are output tokens):

| Phase | Subagent | Task | Tokens | Tool calls | Verdict |
|---|---|---|--:|--:|---|
| M5 Decompose | `ios-architect` | ADR-0007 + app composition contract | 29.9k | 13 | ✓ coherent |
| M5 Verify | `swift-reviewer` | `/ios-review` composition root | 48.7k | 41 | ✓ PASS |
| M6 Verify | `swift-reviewer` | `/ios-review` snapshot/XCUITest/CI | 49.8k | 30 | ✓ PASS |
| M7 Verify | `swift-reviewer` | `/ios-review` l10n + a11y + KMP | 58.0k | 43 | ✗ **FAIL** — caught KMP drift |
| M7 Verify | `swift-reviewer` | `/ios-review` re-review after fixes | 30.4k | 17 | ✓ PASS |
| M8 Verify | `swift-module-builder` | eval scaffold (SakeDomain) | 32.5k | 27 | ✓ 0.90 |

**Success-rate SLO:** 5/6 reviews passed first-try (**83%**); **100%** after the iterate-on-failure repair
loop. The one FAIL is the headline, not an embarrassment — `/ios-review` rejected a Kotlin mapper that
silently passed through an invalid required URL (Swift throws), plus a sign-loss bug in id synthesis;
both were fixed and re-verified. **The spec-coherence gate works.**

**Typed MCP tool.** [`mcp/validate-shop-payload`](mcp/) — a `validate_shop_payload` server with a
JSON-Schema input and structured output (`{valid, errors:[{field,issue}], normalized}`), tested
(`node mcp/validate-shop-payload/test.mjs`). "Never return ambiguous output an LLM must interpret."

**Enforced gates — hooks and CI are guarantees, not memory.**

| Check | When | Enforced by |
|---|---|---|
| format / `swiftlint --strict` | every commit (staged Swift) | `.githooks/pre-commit` |
| `/pre-commit-review` | every Swift commit | pre-commit hook (content-addressed evidence) |
| `/ios-review` | before pushing Swift | `.githooks/pre-push` |
| build + test (Xcode 16 sim) · lint · MCP tests | every PR | CI ([`ci.yml`](.github/workflows/ci.yml)) |
| `/code-review` · `/security-review` · `/eval` · `/visual-eval` | path-filtered PRs | CI (opt-in, secret-gated; `/visual-eval` is advisory — never blocks, ADR-0009) |

### Onboarding a new engineer
Read `CLAUDE.md` → `/scaffold-module <Name>` from a `tech_specs/modules/*` contract → `/tdd` to green →
`/ios-review` before commit → `/eval` before merge. The pipeline encodes the conventions so they're
applied, not just documented.

---

## Cross-platform (Android / KMP)

The specs are platform-agnostic; iOS is one rendering. [`kmp/`](kmp/) renders the `SakeDomain` + data
contract to **Kotlin Multiplatform** — `domain/` (entities, `SakeError`, repository, `GetSakeShops`; pure
Kotlin, zero deps) + `data/` (`@Serializable ShopDTO` + `ShopMapper`). It's **compile-verified with
`kotlinc`** (domain alone, and domain + data with the kotlinx.serialization plugin — the generated
`ShopDTO$$serializer` proves the data contract round-trips). The Swift↔Kotlin mapping table and the build
commands are in [`tech_specs/cross-platform/kmp-rendering.md`](tech_specs/cross-platform/kmp-rendering.md)
and [`kmp/README.md`](kmp/README.md). Centralized DesignSystem tokens also make a Material re-theme a
token swap, not an architecture change (ADR-0001).

---

## Decisions (ADRs)

| ADR | Decision |
|---|---|
| [0001](tech_specs/adr/0001-hig-over-material.md) | HIG over Material — native iOS; tokens keep a Material re-theme trivial |
| [0002](tech_specs/adr/0002-remote-plus-offline-fallback.md) | Remote fetch + offline bundled fallback |
| [0003](tech_specs/adr/0003-multi-package-spm.md) | Multi-package SPM (the dependency rule is structural) |
| [0004](tech_specs/adr/0004-swift-testing-and-snapshots.md) | Swift Testing + snapshots + XCUITest |
| [0005](tech_specs/adr/0005-deployment-target.md) | Deployment iOS 17 / macOS 14 (current − 2) |
| [0006](tech_specs/adr/0006-sdd-coherence.md) | Spec-driven model — spec-anchored, not pure regeneration |
| [0007](tech_specs/adr/0007-xcodegen-project-generation.md) | XcodeGen — `project.yml` source of truth, commit both |
| [0008](tech_specs/adr/0008-data-layer-tiers.md) | Data-layer tiers — local-first / stale-while-revalidate (Tier 1); Tier 2 (observe) documented, not built |
| [0009](tech_specs/adr/0009-visual-eval.md) | Advisory AI visual eval — a VLM judge over snapshot baselines; complements pixel snapshots, never gates |

---

## What I'd do next

**Full offline-first (Tier 2, [ADR-0008](tech_specs/adr/0008-data-layer-tiers.md))** — a local SSOT with
an `observe()` / `AsyncStream` repository contract + upsert/delete reconciliation, the moment the data
turns mutable / multi-device / real-time (today's read-only list is right-sized at Tier 1's local-first
SWR) · map clustering · image prefetching · pagination-ready repository · snapshot matrices across
light/dark × Dynamic Type · UI-test the offline/error paths · a full KMP `:shared` Gradle module + a
Compose `ShopListScreen` from the same specs · push notifications (APNs + FCM) · hosted DocC via CI ·
promote the new advisory visual eval ([ADR-0009](tech_specs/adr/0009-visual-eval.md)) to a blocking gate
once calibrated (known-bad fixture + run-to-run stability), add fresh-render visual cases, and broaden
the MCP catalog + LLM-as-judge eval coverage.

---

*Built with Claude Code. The [`.claude/`](.claude/) pipeline, [`tech_specs/`](tech_specs/), evals, and MCP
tool are committed as evidence of how — see the AI-DLC section above.*
