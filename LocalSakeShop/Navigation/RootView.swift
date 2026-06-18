import DesignSystem
import SakeDomain
import ShopDetailFeature
import ShopListFeature
import SwiftUI

/// The app's root view: a `NavigationStack` driven by ``AppRouter``'s typed path. It wires the list
/// screen's row-selection closure to a push and resolves each ``Route`` to its detail screen. View
/// models come from the ``CompositionRoot``, so the view stays declarative.
@MainActor
struct RootView: View {
    private let composition: CompositionRoot
    @State private var router: AppRouter
    @State private var listViewModel: ShopListViewModel

    init(composition: CompositionRoot) {
        self.composition = composition
        _router = State(initialValue: AppRouter())
        _listViewModel = State(initialValue: composition.makeShopListViewModel())
    }

    var body: some View {
        NavigationStack(path: $router.path) {
            ShopListView(viewModel: listViewModel) { shop in
                router.showDetail(shop)
            }
            .navigationDestination(for: Route.self) { route in
                switch route {
                case let .detail(shop):
                    ShopDetailView(viewModel: composition.makeShopDetailViewModel(for: shop))
                }
            }
        }
        .tint(SemanticColor.accent)
    }
}
