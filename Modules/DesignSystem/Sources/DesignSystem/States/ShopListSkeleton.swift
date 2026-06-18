import SwiftUI

/// A loading **skeleton** for the shop list: redacted placeholder rows that mirror the real row layout,
/// so the first load reads as "content is arriving" rather than a bare spinner. Non-interactive; the
/// block-character placeholders are masked to grey bars and hidden from VoiceOver, which hears "Loading".
public struct ShopListSkeleton: View {
    private let rowCount: Int

    public init(rowCount: Int = 8) {
        self.rowCount = rowCount
    }

    public var body: some View {
        VStack(spacing: Spacing.md) {
            ForEach(0 ..< rowCount, id: \.self) { _ in
                // Block characters are masked by `.redacted` into grey bars — never shown as text, so
                // they carry no user-facing copy to localize.
                ShopRowView(title: "████████████", subtitle: "██████████████████", rating: 4.0)
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .redacted(reason: .placeholder)
        .disabled(true)
        .accessibilityElement()
        .accessibilityLabel(Text("Loading", bundle: .module, comment: "Loading state VoiceOver label."))
    }
}
