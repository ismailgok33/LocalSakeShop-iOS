import Foundation
import SakeDomain

/// Opens a location in a maps experience. Owned by the detail feature so opening is testable; the
/// concrete MapKit-backed implementation is the App's job (M5) and stays out of this feature, keeping
/// it free of MapKit/UIKit imports.
///
/// The implementation should drop a pin at `coordinate` (labelled `name`) and fall back to opening
/// `fallbackURL` (the shop's Google Maps link) in the browser when a native map item can't be shown.
public protocol MapsOpening: Sendable {
    func open(coordinate: Coordinate, name: String, fallbackURL: URL)
}
