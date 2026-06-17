import Foundation
import ShopDetailFeature

/// No-op `WebOpening` for snapshot tests.
struct NoopWebOpener: WebOpening {
    func open(_: URL) {}
}
