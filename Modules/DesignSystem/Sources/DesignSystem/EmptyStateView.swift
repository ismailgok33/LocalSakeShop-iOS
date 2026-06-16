import SwiftUI

/// An empty state with an explanatory message.
public struct EmptyStateView: View {
    private let message: String

    public init(message: String) {
        self.message = message
    }

    public var body: some View {
        VStack(spacing: Spacing.md) {
            Image(systemName: "tray")
                .font(.largeTitle)
                .foregroundStyle(SemanticColor.secondaryText)
            Text(message)
                .font(Typography.body)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
