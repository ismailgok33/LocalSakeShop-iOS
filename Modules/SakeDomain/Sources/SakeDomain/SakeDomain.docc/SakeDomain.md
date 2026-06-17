# ``SakeDomain``

The pure-Swift domain layer for browsing local sake shops — entities, the repository protocol, the error
taxonomy, and use cases.

## Overview

`SakeDomain` is the inward-most module of the architecture: it imports **no framework** (no SwiftUI, no
URLSession) and **no other module**, so it is the platform-agnostic core that `SakeData`, the feature
modules, and the cross-platform KMP rendering all build on. Dependencies point inward toward it; nothing
points out.

The source payload has no `id` field — and several shops share an identical address *and* coordinate — so
identity is **synthesized deterministically** from the name and coordinate. See
``SakeShop/synthesizedID(name:coordinate:)``: the same input always yields the same id, and CJK names are
preserved.

The repository is an abstraction (`async throws`); use cases and ViewModels depend on the protocol, never
on a concrete data type (constructor dependency injection).

## Topics

### Entities

- ``SakeShop``
- ``Coordinate``

### Errors

- ``SakeError``

### Repository & use cases

- ``SakeShopRepository``
- ``GetSakeShops``
