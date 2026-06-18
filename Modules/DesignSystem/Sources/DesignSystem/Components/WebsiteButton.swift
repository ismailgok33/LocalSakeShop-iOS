import SwiftUI

/// A button to open the shop's website. Opening is injected by the app (the detail feature owns
/// `WebOpening`), so DesignSystem imports neither SafariServices nor UIKit.
public struct WebsiteButton: View {
    private let action: () -> Void

    public init(action: @escaping () -> Void) {
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Label {
                Text("Visit website", bundle: .module)
            } icon: {
                Image(systemName: "safari")
            }
            .font(Typography.body)
        }
        .buttonStyle(.bordered)
        .accessibilityHint(Text("Opens the website", bundle: .module))
    }
}
