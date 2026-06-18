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
        case .loaded:
            loadedContent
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

    /// The loaded list with search + sort applied. Renders `visibleShops`, or a "no results" surface when
    /// a query matches nothing; `.searchable` + the sort menu stay attached across both so the user can
    /// always edit the query or change the order.
    private var loadedContent: some View {
        Group {
            if viewModel.visibleShops.isEmpty {
                ContentUnavailableView.search(text: viewModel.searchText)
            } else {
                shopList(viewModel.visibleShops)
            }
        }
        .searchable(
            text: $viewModel.searchText,
            prompt: Text("Search shops", bundle: .module, comment: "Search field prompt on the shop list.")
        )
        .toolbar { sortMenu }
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

    @ToolbarContentBuilder
    private var sortMenu: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Menu {
                Picker(
                    selection: $viewModel.sortOrder,
                    label: Text("Sort", bundle: .module, comment: "Sort menu label.")
                ) {
                    ForEach(ShopSortOrder.allCases) { order in
                        sortLabel(order).tag(order)
                    }
                }
            } label: {
                Label {
                    Text("Sort", bundle: .module, comment: "Sort menu label.")
                } icon: {
                    Image(systemName: "arrow.up.arrow.down")
                }
            }
        }
    }

    private func sortLabel(_ order: ShopSortOrder) -> Text {
        switch order {
        case .default:
            Text("Default", bundle: .module, comment: "Sort option: original data order.")
        case .ratingHighToLow:
            Text("Highest rated", bundle: .module, comment: "Sort option: rating high to low.")
        case .nameAscending:
            Text("Name", bundle: .module, comment: "Sort option: alphabetical by name.")
        }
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
