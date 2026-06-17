import Observation
import SakeDomain

/// Owns the navigation stack's typed path. The navigation host binds to ``path``; features report
/// selection through a closure and stay ignorant of this router (coherent with `01-architecture.md`).
@Observable
@MainActor
final class AppRouter {
    var path: [Route]

    init(path: [Route] = []) {
        self.path = path
    }

    /// Pushes the detail screen for `shop`.
    func showDetail(_ shop: SakeShop) {
        path.append(.detail(shop))
    }
}
