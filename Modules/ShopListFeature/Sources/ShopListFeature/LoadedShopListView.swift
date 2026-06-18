import DesignSystem
import SakeDomain
import SwiftUI

/// The `.loaded` shop list: a searchable, sortable, pull-to-refresh `List`.
///
/// Extracted into its own `View` so the `.searchable` / `.refreshable` host keeps a **stable identity**
/// across navigation push/pop and pull-to-refresh. Previously these modifiers hung off an inline `Group`
/// buried in `ShopListView`'s state `switch`; on iOS 26.2 that host failed to reconcile across a
/// PTR → push detail → pop → PTR sequence, so SwiftUI installed a *duplicate* search bar (the original
/// stopped receiving input). A dedicated `View` with a single stable `List` is the configuration the
/// search field is documented to anchor to, which keeps exactly one search bar registered.
///
/// The "no results" surface is an `overlay` on that same stable `List` (rather than swapping the whole
/// content out from under `.searchable`), so the search field — and the ability to edit the query that
/// produced the empty result — never leaves the hierarchy.
struct LoadedShopListView: View {
    @Bindable var viewModel: ShopListViewModel
    let onSelect: (SakeShop) -> Void

    var body: some View {
        List(viewModel.visibleShops) { shop in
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
        .overlay {
            if viewModel.visibleShops.isEmpty {
                ContentUnavailableView.search(text: viewModel.searchText)
            }
        }
        .refreshable { await viewModel.refresh() }
        .searchable(
            text: $viewModel.searchText,
            prompt: Text("Search shops", bundle: .module, comment: "Search field prompt on the shop list.")
        )
        .toolbar { sortMenu }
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
