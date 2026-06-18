import DesignSystem
import SakeDomain
import SwiftUI

/// The shop-list screen. Declarative and dumb: it renders whatever `ViewState` the ViewModel exposes
/// (loading / loaded / empty / error+retry) and reports row taps via `onSelect`. Navigation is owned by
/// the App composition root, not this feature.
public struct ShopListView: View {
    @State private var viewModel: ShopListViewModel
    private let onSelect: (SakeShop) -> Void

    public init(viewModel: ShopListViewModel, onSelect: @escaping (SakeShop) -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.onSelect = onSelect
    }

    public var body: some View {
        content
            .navigationTitle(Text("Sake Shops", bundle: .module, comment: "Title of the shop list screen."))
            .task { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .loading:
            ShopListSkeleton()
        case let .loaded(shops):
            shopList(shops)
        case .empty:
            EmptyStateView(
                message: String(
                    localized: "No sake shops found",
                    bundle: .module,
                    comment: "Empty state shown when there are no shops to display."
                )
            )
        case let .error(error):
            ErrorStateView(message: error.message) {
                Task { await viewModel.retry() }
            }
        }
    }

    private func shopList(_ shops: [SakeShop]) -> some View {
        List(shops) { shop in
            Button {
                onSelect(shop)
            } label: {
                ShopRowView(title: shop.name, subtitle: shop.address, rating: shop.rating)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(Text("Shows shop details", bundle: .module, comment: "Hint on a shop row."))
        }
        .listStyle(.plain)
        .refreshable { await viewModel.refresh() }
    }
}

#if DEBUG
    @MainActor
    private func previewViewModel(
        _ outcome: PreviewShopRepository.Outcome
    ) -> ShopListViewModel {
        ShopListViewModel(getSakeShops: GetSakeShops(repository: PreviewShopRepository(outcome: outcome)))
    }

    #Preview("Loaded") {
        NavigationStack {
            ShopListView(viewModel: previewViewModel(.success(PreviewSupport.sampleShops))) { _ in }
        }
    }

    #Preview("Empty") {
        NavigationStack {
            ShopListView(viewModel: previewViewModel(.success([]))) { _ in }
        }
    }

    #Preview("Loading") {
        NavigationStack {
            ShopListView(viewModel: previewViewModel(.pending)) { _ in }
        }
    }

    #Preview("Error") {
        NavigationStack {
            ShopListView(viewModel: previewViewModel(.failure(.offline))) { _ in }
        }
    }
#endif
