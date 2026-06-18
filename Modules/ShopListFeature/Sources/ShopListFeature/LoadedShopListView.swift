import DesignSystem
import SakeDomain
import SwiftUI

/// The `.loaded` shop list: a searchable, sortable, pull-to-refresh `List`.
///
/// **Single, pinned search field.** iOS 26 resolves `.searchable` placement *automatically* — on iPhone it
/// floats the field into the bottom Liquid Glass bar. Across a push-detail → pop (and pull-to-refresh) that
/// automatic placement flip-flops between the bottom bar and the top navigation-bar drawer: the system
/// spawns a second field at the top and orphans the bottom one (it visibly stops accepting input). We remove
/// the ambiguity by pinning the field explicitly to the navigation-bar drawer (`searchPlacement`), so there
/// is exactly one search field in one fixed location regardless of navigation. macOS has no such drawer, so
/// it keeps `.automatic`.
///
/// The screen is also its own `View` (stable identity) with the "no results" surface as an `overlay` on the
/// one stable `List` — so `.searchable` / `.refreshable` anchor to a single host and the field (and the
/// ability to edit the query that produced an empty result) never leaves the hierarchy.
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
            placement: Self.searchPlacement,
            prompt: Text("Search shops", bundle: .module, comment: "Search field prompt on the shop list.")
        )
        .toolbar { sortMenu }
    }

    /// Pin the search field to the navigation-bar drawer so iOS 26 doesn't auto-float it between the bottom
    /// Liquid Glass bar and the top bar across a push/pop (which duplicated it). `.always` keeps it visible so
    /// no scroll-driven show/hide state interacts with the navigation transition. macOS has no drawer → keep
    /// `.automatic` (this view only ever ships in the iOS app; the macOS path exists so the package builds for
    /// `swift test`).
    private static var searchPlacement: SearchFieldPlacement {
        #if os(iOS)
            .navigationBarDrawer(displayMode: .always)
        #else
            .automatic
        #endif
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
