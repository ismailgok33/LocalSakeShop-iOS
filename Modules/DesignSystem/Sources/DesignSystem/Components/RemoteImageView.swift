import SwiftUI

/// A remote image with placeholder / loading / failure / nil states. The loader is injectable.
///
/// Fills the frame the consumer provides and center-crops the overflow (aspect-fill + rounded
/// corners), so a fixed-size frame renders a uniform image box regardless of the source image's
/// aspect ratio — a tall photo and a wide photo both land as the same clean card.
public struct RemoteImageView: View {
    private let url: URL?
    private let loader: ImageLoading
    @State private var image: Image?
    @State private var didFail = false

    public init(url: URL?, loader: ImageLoading = URLSessionImageLoader()) {
        self.url = url
        self.loader = loader
    }

    public var body: some View {
        // `Color.clear` adopts exactly the size the consumer proposes; the overlaid content draws into
        // that box (the loaded image overflows it via `scaledToFill`) and the rounded-rect clip masks
        // the overflow. Net effect: aspect-fill + center-crop into a uniform, rounded box.
        Color.clear
            .overlay { content }
            .clipShape(.rect(cornerRadius: Radius.md))
            .task(id: url) { await reload() }
    }

    @ViewBuilder
    private var content: some View {
        if let image {
            image.resizable().scaledToFill()
        } else {
            ZStack {
                SemanticColor.surface
                Image(systemName: didFail || url == nil ? "photo" : "hourglass")
                    .foregroundStyle(SemanticColor.secondaryText)
            }
        }
    }

    private func reload() async {
        image = nil
        didFail = false
        guard let url else {
            didFail = true
            return
        }
        if let loaded = await loader.load(url) {
            image = loaded
        } else {
            didFail = true
        }
    }
}
