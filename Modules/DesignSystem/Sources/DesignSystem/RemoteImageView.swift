import SwiftUI

/// A remote image with placeholder / loading / failure / nil states. The loader is injectable.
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
        content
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
