import SwiftUI
#if canImport(UIKit)
    import UIKit
#elseif canImport(AppKit)
    import AppKit
#endif

/// Default `ImageLoading` backed by `URLSession` (and its `URLCache`). Decodes via the platform image.
public struct URLSessionImageLoader: ImageLoading {
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func load(_ url: URL) async -> Image? {
        guard let (data, _) = try? await session.data(from: url) else { return nil }
        return Self.image(from: data)
    }

    private static func image(from data: Data) -> Image? {
        #if canImport(UIKit)
            return UIImage(data: data).map(Image.init(uiImage:))
        #elseif canImport(AppKit)
            return NSImage(data: data).map(Image.init(nsImage:))
        #else
            return nil
        #endif
    }
}
