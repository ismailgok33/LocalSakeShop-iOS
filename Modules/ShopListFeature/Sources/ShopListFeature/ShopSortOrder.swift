import SakeDomain

/// How the shop list is ordered. Presentation state owned by the list feature (the domain's
/// `GetSakeShops` stays unchanged); `default` preserves the data's original order.
public enum ShopSortOrder: CaseIterable, Identifiable, Sendable {
    case `default`
    case ratingHighToLow
    case nameAscending

    public var id: Self {
        self
    }

    /// Returns `shops` ordered by this option. Rating ties are broken by name so the order is
    /// deterministic (important for tests + snapshots); `default` preserves the input order.
    func applied(to shops: [SakeShop]) -> [SakeShop] {
        switch self {
        case .default:
            shops
        case .ratingHighToLow:
            shops.sorted { lhs, rhs in
                lhs.rating == rhs.rating
                    ? lhs.name.localizedCompare(rhs.name) == .orderedAscending
                    : lhs.rating > rhs.rating
            }
        case .nameAscending:
            shops.sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
        }
    }
}
