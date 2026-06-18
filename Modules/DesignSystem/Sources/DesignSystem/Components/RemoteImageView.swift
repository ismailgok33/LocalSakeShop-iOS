import SwiftUI

/// A remote image with four explicit states — loading / loaded / empty / failed — and an injectable loader.
///
/// Fills the frame the consumer provides and center-crops the overflow (aspect-fill + rounded corners),
/// so a fixed-size frame renders a uniform image box regardless of the source image's aspect ratio.
///
/// The states mirror the app's `ViewState` philosophy: a `nil` URL is an *expected absence* (a calm
/// "No photo" placeholder, no action), while a load failure is an *error* (a Retry button, with one
/// automatic retry for transient failures). Accessibility is owned per state, so VoiceOver never reads a
/// misleading "Photo of …" when there is no photo — pass the loaded-image description as `contentDescription`.
public struct RemoteImageView: View {
    /// The resolved load state. `empty` is derived synchronously from a `nil` URL; `loaded`/`failed` come
    /// from the async load (with one auto-retry) in `resolvedPhase`.
    enum Phase {
        case loading
        case loaded(Image)
        case empty
        case failed
    }

    private let url: URL?
    private let contentDescription: String?
    private let loader: ImageLoading
    @State private var phase: Phase

    public init(url: URL?, contentDescription: String? = nil, loader: ImageLoading = URLSessionImageLoader()) {
        self.url = url
        self.contentDescription = contentDescription
        self.loader = loader
        // A `nil` URL resolves synchronously, so the "No photo" state renders without waiting on `.task`.
        _phase = State(initialValue: url == nil ? .empty : .loading)
    }

    public var body: some View {
        // `Color.clear` adopts exactly the size the consumer proposes; the overlaid content draws into
        // that box (a loaded image overflows it via `scaledToFill`) and the rounded-rect clip masks the
        // overflow. Net effect: aspect-fill + center-crop into a uniform, rounded box.
        Color.clear
            .overlay { content }
            .clipShape(.rect(cornerRadius: Radius.md))
            .task(id: url) { await reload() }
    }

    @ViewBuilder
    private var content: some View {
        switch phase {
        case .loading:
            placeholder { ProgressView() }
                .accessibilityLabel(Text("Loading", bundle: .module, comment: "Loading state VoiceOver label."))
        case let .loaded(image):
            loadedImage(image)
        case .empty:
            placeholder {
                stateGlyph(
                    symbol: "photo",
                    caption: Text("No photo", bundle: .module, comment: "No-photo placeholder label.")
                )
            }
            .accessibilityLabel(Text("No photo", bundle: .module, comment: "No-photo placeholder label."))
        case .failed:
            Button {
                Task { await reload() }
            } label: {
                placeholder {
                    stateGlyph(
                        symbol: "exclamationmark.triangle",
                        caption: Text("Retry", bundle: .module, comment: "Retry affordance on the failed-image state."),
                        tint: SemanticColor.destructive
                    )
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(
                "Couldn't load the photo",
                bundle: .module,
                comment: "Failed-image VoiceOver label."
            ))
            .accessibilityHint(Text("Retry", bundle: .module, comment: "Failed-image VoiceOver retry hint."))
        }
    }

    @ViewBuilder
    private func loadedImage(_ image: Image) -> some View {
        if let contentDescription {
            image.resizable().scaledToFill()
                .accessibilityLabel(contentDescription)
        } else {
            image.resizable().scaledToFill()
                .accessibilityHidden(true)
        }
    }

    private func placeholder(@ViewBuilder _ content: () -> some View) -> some View {
        ZStack {
            SemanticColor.surface
            content()
        }
    }

    private func stateGlyph(symbol: String, caption: Text, tint: Color = SemanticColor.secondaryText) -> some View {
        VStack(spacing: Spacing.sm) {
            Image(systemName: symbol)
                .font(.largeTitle)
            caption
                .font(Typography.caption)
        }
        .foregroundStyle(tint)
    }

    private func reload() async {
        guard let url else {
            phase = .empty
            return
        }
        phase = .loading
        phase = await Self.resolvedPhase(url: url, loader: loader, retryDelay: Self.retryDelay)
    }

    /// One automatic retry after a short backoff absorbs transient blips before surfacing `failed`.
    private static let retryDelay: Duration = .milliseconds(400)

    /// Loads `url`, retrying once after `retryDelay`, and reports the resolved phase. Pure (touches no view
    /// state) so the load/retry decision is unit-testable with a stubbed `ImageLoading`.
    static func resolvedPhase(url: URL, loader: ImageLoading, retryDelay: Duration) async -> Phase {
        if let image = await loader.load(url) { return .loaded(image) }
        try? await Task.sleep(for: retryDelay)
        if let image = await loader.load(url) { return .loaded(image) }
        return .failed
    }
}
