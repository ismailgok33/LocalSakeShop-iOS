# Golden — visual / detail-edge-empty

**Image:** `LocalSakeShopSnapshotTests/__Snapshots__/ShopDetailSnapshotTests/test_detail_nilPicture_noWebsite_showsPlaceholderHidesWebsiteButton.1.png`
**View:** `ShopDetailFeature.ShopDetailView` — edge state: `pictureURL == nil`, `websiteURL == nil`.

## Intent — what must be visually true
- Because there is **no picture**, a **"No photo" placeholder** is shown in the image area (not a broken
  image, not a blank crash gap).
- Because there is **no website**, the **website button is absent** (correctly hidden, not shown disabled).
- The remaining fields — **name, description, rating, address** — are still present and legible.
- Layout stays coherent with the two elements removed (no large empty hole, no overlap).

## State
`.loaded` detail with nil picture + nil website (graceful degradation).
