import Foundation
import Observation
import SakeDomain

/// Drives the shop-detail screen: exposes the shop's display values and handles the two injected
/// side-effects (open in Maps, open the website). All opening goes through injected protocols so the
/// behaviour is testable and this feature stays free of MapKit/SafariServices.
@Observable
@MainActor
public final class ShopDetailViewModel {
    private let shop: SakeShop
    private let mapsOpener: any MapsOpening
    private let webOpener: any WebOpening

    public init(shop: SakeShop, mapsOpener: any MapsOpening, webOpener: any WebOpening) {
        self.shop = shop
        self.mapsOpener = mapsOpener
        self.webOpener = webOpener
    }

    // MARK: - Display values

    public var name: String {
        shop.name
    }

    public var description: String {
        shop.description
    }

    public var address: String {
        shop.address
    }

    public var rating: Double {
        shop.rating
    }

    public var pictureURL: URL? {
        shop.pictureURL
    }

    public var hasWebsite: Bool {
        shop.websiteURL != nil
    }

    // MARK: - Actions

    /// Opens the shop's location in Maps, dropping a pin at its coordinate and falling back to the
    /// Google Maps link in the browser.
    public func openAddress() {
        mapsOpener.open(coordinate: shop.coordinate, name: shop.name, fallbackURL: shop.googleMapsURL)
    }

    /// Opens the shop's website, if it has one. No-op when the shop has no website (the view also hides
    /// the button in that case).
    public func openWebsite() {
        guard let websiteURL = shop.websiteURL else { return }
        webOpener.open(websiteURL)
    }
}
