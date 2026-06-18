# Golden — visual / empty-state

**Image:** `LocalSakeShopSnapshotTests/__Snapshots__/DesignSystemSnapshotTests/test_emptyStateView_rendersMessage.1.png`
**View:** `DesignSystem.EmptyStateView` — the empty surface (spec: [`design-system.md`](../../../tech_specs/modules/design-system.md)).

## Intent — what must be visually true
- An **empty-state message** is visible (e.g. "No sake shops found"), fully legible.
- The surface reads as a **neutral empty** state — **no** error styling and **no** Retry button
  (distinct from `ErrorStateView`).
- Composition is centered/clean; nothing truncated.

## State
`.empty` — a tailored empty surface, deliberately distinct from `.error`.
