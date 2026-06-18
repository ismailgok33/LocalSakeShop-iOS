# Golden — visual / shop-row-cjk-xxl

**Image:** `LocalSakeShopSnapshotTests/__Snapshots__/DesignSystemSnapshotTests/test_shopRowView_dynamicTypeAccessibilityXXXL_cjkNoTruncation.1.png`
**View:** `DesignSystem.ShopRowView` at Dynamic Type **accessibility5 (XXXL)** with **CJK** content (R4.3).

This is the highest-value case: it exercises exactly what pixel-diff cannot judge — *whether the
oversized CJK text remained fully legible rather than being clipped*.

## Intent — what must be visually true
- The Japanese **name** (`信州スシサカバ 寿しなの`) is fully visible — it **wraps to multiple lines**
  rather than truncating with an ellipsis or being cut at the frame edge.
- The Japanese **address** (`〒380-0824 長野県…`) is likewise fully visible (wrapped, not clipped).
- The **rating** remains visible alongside the wrapped text.
- CJK glyphs render correctly (no boxes / mojibake).

## State
`.loaded` row at `.dynamicTypeSize(.accessibility5)`. **No truncation** is the blocker (criterion 2).
