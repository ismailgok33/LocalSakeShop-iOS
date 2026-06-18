# Accessibility & Localization audit

Accessibility is a default here, not a pass (CLAUDE.md). This is the M7 audit: each requirement from
[`00-product-requirements.md`](00-product-requirements.md) R4, where it is satisfied, and how it is
verified.

## Checklist

| Req | Requirement | Satisfied by | Verified by |
|---|---|---|---|
| **R4.1** | Every interactive element has a label | List rows combine name + address + rating into one labelled element (`ShopListView` `.accessibilityElement(.combine)` + hint "Shows shop details"); `AddressLink`/`WebsiteButton` carry visible labels + hints ("Opens in Maps", "Opens the website"); the detail hero image has a "Photo of {name}" label | On-device VoiceOver; snapshot baselines |
| **R4.2** | A rating reads as "N out of 5 stars" | `StarRating.accessibilityLabel` produces a single combined label; `StarRatingView`/`RatingBadge` ignore children and expose it | `DesignSystemTests.StarRatingTests`; the value is rendered in the snapshots |
| **R4.3** | Dynamic Type to accessibility XXL without truncation, incl. CJK | Text uses `.fixedSize(horizontal:false, vertical:true)` + multi-line; the detail is a `ScrollView`; rows grow vertically | **Committed snapshot baselines at `.accessibility5`**: `test_shopRowView_dynamicTypeAccessibilityXXXL_cjkNoTruncation` (CJK name wraps to 2 lines, 〒 address to 3, rating still visible) and `test_detail_dynamicTypeAccessibilityXXXL_noTruncation` |
| **R4.4** | All user-facing strings come from the String Catalog (EN + JA) | Per-module `Localizable.xcstrings` (DesignSystem, ShopListFeature, ShopDetailFeature) resolved via `bundle: .module`; the app declares its languages via `InfoPlist.xcstrings` (also localizes the display name 地酒店) | On-device launch in Japanese — list title → 日本酒店, website button → ウェブサイトを開く (`docs/media/03-ja-list.png`, `04-ja-detail.png`) |
| — | Contrast (WCAG 1.4.3 / 1.4.11) | Text uses system label colours; the **rating tint uses the AA-tuned `accent` amber** (~5.9:1 on white) — *not* `Color.yellow`, which fails (~1.3–1.5:1). The detail shop name carries `.isHeader`. | Computed contrast ratios + visual review. **Trade-off:** the system *secondary* label (address subtitle, description) is ~3.3–3.5:1 — Apple's standard secondary colour, below strict AA for normal text; kept as the native token by choice rather than silently claimed compliant. |

## Localization architecture
Strings live **in the module that renders them** — each feature/design module ships its own
`Localizable.xcstrings`, mirroring the modular dependency rule (a module is self-contained, including its
copy). Calls pass `bundle: .module` so resolution targets the module's own catalog. SwiftUI chooses the
language from the app's effective localization, so the **app** must declare the supported languages; it
does so with an `InfoPlist.xcstrings` (which also localizes `CFBundleDisplayName`). Shop name, description
and address are **data**, not UI chrome, and are intentionally not localized.

## What's verified vs. what's next
- **Verified:** combined a11y labels, "N out of 5 stars", Dynamic Type XXL + CJK no-truncation (pixel
  baselines), EN/JA on device.
- **Next (roadmap):** VoiceOver rotor/order tuning, RTL pseudo-localization, accessibility-identifier pass
  for richer UI-test queries, and live light/dark × Dynamic-Type snapshot matrices. The interpolated
  VoiceOver strings ("N out of 5 stars", "Photo of …") carry JA translations whose format-specifier keys
  should be re-confirmed against VoiceOver on device.
