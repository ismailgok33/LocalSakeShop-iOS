import DesignSystem
import Foundation
import Observation
import SakeDomain

/// Drives the shop-list screen: loads shops through the `GetSakeShops` use case and exposes a
/// `ViewState` for the view to render. Maps `SakeError` to a `UserFacingError` so no raw error reaches
/// the UI.
@Observable
@MainActor
public final class ShopListViewModel {
    public private(set) var state: ViewState<[SakeShop]> = .loading
    public var searchText: String = ""
    public var sortOrder: ShopSortOrder = .default

    private let getSakeShops: GetSakeShops

    public init(getSakeShops: GetSakeShops) {
        self.getSakeShops = getSakeShops
    }

    /// The shops to display: the loaded list filtered by `searchText` (name or address, case- and
    /// diacritic-insensitive) then ordered by `sortOrder`. Empty unless `state` is `.loaded`.
    public var visibleShops: [SakeShop] {
        guard case let .loaded(shops) = state else { return [] }
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let filtered = query.isEmpty ? shops : shops.filter { $0.matches(query) }
        return sortOrder.applied(to: filtered)
    }

    public func load() async {
        state = .loading
        await fetch()
    }

    /// Reloads without flipping to `.loading`, so pull-to-refresh keeps the current list visible while
    /// the system refresh indicator spins.
    public func refresh() async {
        await fetch()
    }

    public func retry() async {
        await load()
    }

    private func fetch() async {
        do {
            let shops = try await getSakeShops()
            state = shops.isEmpty ? .empty : .loaded(shops)
        } catch let error as SakeError {
            state = .error(UserFacingError(sakeError: error))
        } catch {
            state = .error(UserFacingError(sakeError: .unknown))
        }
    }
}

private extension SakeShop {
    /// Case- and diacritic-insensitive match of `query` against the shop's name or address — so "kadode"
    /// finds "Kadode" and a postal/area substring finds the shop (CJK- and romaji-safe).
    func matches(_ query: String) -> Bool {
        let options: String.CompareOptions = [.caseInsensitive, .diacriticInsensitive]
        return name.range(of: query, options: options) != nil
            || address.range(of: query, options: options) != nil
    }
}
