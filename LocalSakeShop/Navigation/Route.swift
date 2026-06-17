import SakeDomain

/// A typed navigation destination for the app's `NavigationStack`.
///
/// `Hashable` (required by `navigationDestination(for:)`) is implemented here, in the App, by hashing
/// the shop's synthesized `id`. `SakeShop`/`Coordinate` stay `Equatable + Sendable` only — the domain
/// is not widened to add `Hashable` (CLAUDE.md "minimal surface area").
enum Route: Hashable {
    case detail(SakeShop)

    static func == (lhs: Route, rhs: Route) -> Bool {
        switch (lhs, rhs) {
        case let (.detail(left), .detail(right)):
            left.id == right.id
        }
    }

    func hash(into hasher: inout Hasher) {
        switch self {
        case let .detail(shop):
            hasher.combine(shop.id)
        }
    }
}
