import Foundation
import SakeDomain
@testable import ShopDetailFeature

/// Dedicated test double for `MapsOpening`, kept in its own file (not inline in a test). Captures the
/// arguments of each `open` call so tests can assert the coordinate, name, and fallback URL passed.
///
/// `@unchecked Sendable` is safe here: each test owns its instance and drives it from a single
/// `@MainActor` task, so the captured properties are never accessed concurrently.
final class SpyMapsOpener: MapsOpening, @unchecked Sendable {
    struct Call: Equatable {
        let coordinate: Coordinate
        let name: String
        let fallbackURL: URL
    }

    private(set) var calls: [Call] = []

    func open(coordinate: Coordinate, name: String, fallbackURL: URL) {
        calls.append(Call(coordinate: coordinate, name: name, fallbackURL: fallbackURL))
    }
}
