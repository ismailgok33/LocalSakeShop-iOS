import DesignSystem
import SakeDomain
import Testing
@testable import LocalSakeShop

@MainActor
struct CompositionRootTests {
    @Test
    func test_compositionRoot_makesShopListViewModel() {
        let viewModel = CompositionRoot().makeShopListViewModel()
        #expect(viewModel.state == .loading)
    }

    @Test
    func test_compositionRoot_makesShopDetailViewModel_forShop() {
        let shop = SakeShopFixtures.make(name: "Kadode")
        let viewModel = CompositionRoot().makeShopDetailViewModel(for: shop)
        #expect(viewModel.name == shop.name)
        #expect(viewModel.address == shop.address)
        #expect(viewModel.hasWebsite == true)
    }
}
