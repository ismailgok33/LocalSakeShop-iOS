import SwiftUI

/// An error state with a message and a Retry action.
public struct ErrorStateView: View {
    private let message: String
    private let retry: () -> Void

    public init(message: String, retry: @escaping () -> Void) {
        self.message = message
        self.retry = retry
    }

    public var body: some View {
        VStack(spacing: Spacing.md) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(SemanticColor.destructive)
            Text(message)
                .font(Typography.body)
                .multilineTextAlignment(.center)
            Button(action: retry) {
                Text("Retry", bundle: .module)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
