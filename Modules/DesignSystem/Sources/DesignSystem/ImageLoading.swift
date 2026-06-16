import SwiftUI

/// Loads an image for a URL. Injected so `RemoteImageView` can be snapshot-tested deterministically.
public protocol ImageLoading: Sendable {
    func load(_ url: URL) async -> Image?
}
