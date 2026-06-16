# Expected output shape — /scaffold-module SakeDomain

A judge checks the generated package against this *shape* (structure + rules, not exact bytes).

    Modules/SakeDomain/
      Package.swift                    # swift-tools 6.x, iOS 26, product SakeDomain, NO dependencies
      Sources/SakeDomain/
        SakeShop.swift                 # one type per file
        Coordinate.swift
        SakeShopRepository.swift       # protocol only
        SakeError.swift
        GetSakeShops.swift             # use case, constructor-injected repository
      Tests/SakeDomainTests/
        GetSakeShopsTests.swift        # @Test per acceptance criterion, uses SakeTestSupport mock

Plus, in the shared test-support package:

    Modules/SakeTestSupport/Sources/SakeTestSupport/
      MockSakeShopRepository.swift     # dedicated mock — call spy + stubbable result

### Must hold
- `Package.swift` declares **zero** dependencies (dependency rule).
- No `import SwiftUI` and no URLSession use in SakeDomain sources.
- No force-unwrap; `SakeShop.id` is synthesized deterministically (the source data has no `id`).
- The mock lives in its own file under `SakeTestSupport`, never inline in the test.
