import Foundation
import Networking
import SakeData
import SakeDomain
import ShopDetailFeature
import ShopListFeature

/// The app's composition root: the single place the dependency graph is constructed (CLAUDE.md rule 6).
///
/// It assembles the data → domain → presentation chain and vends `@MainActor` view models for each
/// screen. The remote source is HTTPS-hosted with a bundled offline fallback (ADR-0002); the concrete
/// Maps/Safari openers are injected here so the feature layer stays free of MapKit/SafariServices.
@MainActor
final class CompositionRoot {
    private let httpClient: any HTTPClient
    private let cache: ShopCache
    private let mapsOpener: any MapsOpening
    private let webOpener: any WebOpening
    private let forceBundledData: Bool

    init(
        httpClient: any HTTPClient = URLSessionHTTPClient(),
        cache: ShopCache = ShopCache(),
        mapsOpener: any MapsOpening = MapItemMapsOpener(),
        webOpener: any WebOpening = SafariWebOpener(),
        forceBundledData: Bool = false
    ) {
        self.httpClient = httpClient
        self.cache = cache
        self.mapsOpener = mapsOpener
        self.webOpener = webOpener
        self.forceBundledData = forceBundledData
    }

    /// Builds the shop-list view model over a fresh repository sharing the app-lifetime cache.
    func makeShopListViewModel() -> ShopListViewModel {
        ShopListViewModel(getSakeShops: GetSakeShops(repository: makeRepository()))
    }

    /// Builds the detail view model for `shop`, injecting the concrete Maps/Web openers.
    func makeShopDetailViewModel(for shop: SakeShop) -> ShopDetailViewModel {
        ShopDetailViewModel(shop: shop, mapsOpener: mapsOpener, webOpener: webOpener)
    }

    /// Local-first / stale-while-revalidate repository (Tier 1, ADR-0008): the disk-backed `local` store
    /// serves the last fetch instantly while a remote refresh writes back, with the bundled source as the
    /// first-run seed and the offline fallback. When no valid remote URL is configured, the bundled
    /// source stands in for the remote so the app still works fully offline.
    private func makeRepository() -> DefaultSakeShopRepository {
        let bundled = BundledShopDataSource()
        let local = makeLocalDataSource()
        guard !forceBundledData, let baseURL = AppConfiguration.remoteShopsBaseURL else {
            return DefaultSakeShopRepository(remote: bundled, local: local, bundled: bundled, cache: cache)
        }
        let remote = RemoteShopDataSource(
            client: httpClient,
            baseURL: baseURL,
            endpoint: AppConfiguration.remoteEndpoint
        )
        return DefaultSakeShopRepository(remote: remote, local: local, bundled: bundled, cache: cache)
    }

    /// The disk-backed local cache (Tier 1, ADR-0008). UI tests get an **ephemeral, per-launch** location
    /// so the offline run starts empty and deterministically seeds from the bundled snapshot — never
    /// reading (or being polluted by) the real persisted cache.
    private func makeLocalDataSource() -> LocalShopDataSource {
        guard forceBundledData else { return LocalShopDataSource() }
        let ephemeral = FileManager.default.temporaryDirectory
            .appendingPathComponent("UITestShopCache-\(UUID().uuidString)", isDirectory: true)
            .appendingPathComponent("shops.json", isDirectory: false)
        return LocalShopDataSource(fileURL: ephemeral)
    }
}
