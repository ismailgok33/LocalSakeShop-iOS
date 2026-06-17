import MapKit
import SakeDomain
import ShopDetailFeature
import UIKit

/// Concrete ``MapsOpening`` for the App: opens the system Maps app at the shop's coordinate, falling
/// back to the Google Maps link in the browser. Keeps MapKit/UIKit out of the feature layer
/// (`shop-detail.md`). Stateless, hence `Sendable`; the map item is built and presented on the main
/// actor so only `Sendable` values (`Coordinate`, `String`, `URL`) cross into the task.
struct MapItemMapsOpener: MapsOpening {
    func open(coordinate: Coordinate, name: String, fallbackURL: URL) {
        Task { @MainActor in
            let placemark = MKPlacemark(
                coordinate: CLLocationCoordinate2D(
                    latitude: coordinate.latitude,
                    longitude: coordinate.longitude
                )
            )
            let mapItem = MKMapItem(placemark: placemark)
            mapItem.name = name
            if mapItem.openInMaps(launchOptions: nil) == false {
                _ = await UIApplication.shared.open(fallbackURL)
            }
        }
    }
}
