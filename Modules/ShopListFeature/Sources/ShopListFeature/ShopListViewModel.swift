import DesignSystem
import Observation
import SakeDomain

/// Drives the shop-list screen: loads shops through the `GetSakeShops` use case and exposes a
/// `ViewState` for the view to render. Maps `SakeError` to a `UserFacingError` so no raw error reaches
/// the UI.
@Observable
@MainActor
public final class ShopListViewModel {
    public private(set) var state: ViewState<[SakeShop]> = .loading

    private let getSakeShops: GetSakeShops

    public init(getSakeShops: GetSakeShops) {
        self.getSakeShops = getSakeShops
    }

    public func load() async {
        state = .loading
        do {
            let shops = try await getSakeShops()
            state = shops.isEmpty ? .empty : .loaded(shops)
        } catch let error as SakeError {
            state = .error(UserFacingError(sakeError: error))
        } catch {
            state = .error(UserFacingError(sakeError: .unknown))
        }
    }

    public func retry() async {
        await load()
    }
}
