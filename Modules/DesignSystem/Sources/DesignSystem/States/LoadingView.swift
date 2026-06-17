import SwiftUI

/// A centered loading state.
public struct LoadingView: View {
    public init() {}

    public var body: some View {
        VStack(spacing: Spacing.md) {
            ProgressView()
            Text("Loading…")
                .font(Typography.caption)
                .foregroundStyle(SemanticColor.secondaryText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Loading")
    }
}
