import Foundation
import SakeDomain
import ShopDetailFeature

/// No-op `MapsOpening` for snapshot tests — opening Maps is a side effect not exercised by snapshots.
struct NoopMapsOpener: MapsOpening {
    func open(coordinate _: Coordinate, name _: String, fallbackURL _: URL) {}
}
