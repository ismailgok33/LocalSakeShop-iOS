import Foundation
@testable import ShopDetailFeature

/// Dedicated test double for `WebOpening`, kept in its own file (not inline in a test). Captures every
/// URL passed to `open` so tests can assert what was opened (and that nothing was opened).
///
/// `@unchecked Sendable` is safe here: each test owns its instance and drives it from a single
/// `@MainActor` task, so `openedURLs` is never accessed concurrently.
final class SpyWebOpener: WebOpening, @unchecked Sendable {
    private(set) var openedURLs: [URL] = []

    func open(_ url: URL) {
        openedURLs.append(url)
    }
}
