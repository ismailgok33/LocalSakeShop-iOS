# Golden — visual / error-state

**Image:** `LocalSakeShopSnapshotTests/__Snapshots__/DesignSystemSnapshotTests/test_errorStateView_rendersMessageAndRetry.1.png`
**View:** `DesignSystem.ErrorStateView` — the error surface (specs: [`design-system.md`](../../../tech_specs/modules/design-system.md), [`shop-list.md`](../../../tech_specs/modules/shop-list.md)).

## Intent — what must be visually true
- A human-readable **error message** is visible (not a raw error / code).
- A **Retry** affordance (button) is visible and clearly actionable.
- An error indication (e.g. a warning icon) reads as an *error* surface, distinct from the empty surface.
- Message is fully visible (not truncated) and legible.

## State
`.error(UserFacingError)` — message **plus** a retry path (no silent failure).
