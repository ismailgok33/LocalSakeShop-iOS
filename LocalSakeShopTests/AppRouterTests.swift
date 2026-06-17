import SakeDomain
import Testing
@testable import LocalSakeShop

@MainActor
struct AppRouterTests {
    @Test
    func test_appRouter_showDetail_appendsDetailRoute() {
        let router = AppRouter()
        let shop = SakeShopFixtures.make()
        router.showDetail(shop)
        #expect(router.path == [.detail(shop)])
    }

    @Test
    func test_route_identity_byShopID() {
        let shop = SakeShopFixtures.make(id: "same-id", name: "Kadode")
        let sameIDDifferentName = SakeShopFixtures.make(id: "same-id", name: "Totally Different Name")
        let differentID = SakeShopFixtures.make(id: "other-id", name: "Kadode")

        #expect(Route.detail(shop) == Route.detail(sameIDDifferentName))
        #expect(Route.detail(shop) != Route.detail(differentID))
    }
}
