import Foundation
import SakeDomain
import Testing
@testable import SakeData

struct BundledShopDataSourceTests {
    @Test func test_bundled_loadsAllShops_fromPackageResource() async throws {
        // Proves the `Bundle.module` resource wiring: the real 10-shop payload is bundled and decodes.
        let shops = try await BundledShopDataSource().load()
        #expect(shops.count == 10)

        // The null-picture edge case survives the bundled path too.
        let midori = try #require(shops.first { $0.name == "Midori Nagano" })
        #expect(midori.pictureURL == nil)
    }

    @Test func test_bundled_missingResource_throws() async {
        // Uses the package-internal initializer (via @testable) to point at a missing resource in the
        // real module bundle, exercising the `.resourceMissing` path.
        let sut = BundledShopDataSource(bundle: .module, resourceName: "does-not-exist")
        await #expect(throws: BundledShopDataSource.BundledShopError.resourceMissing) {
            _ = try await sut.load()
        }
    }
}
