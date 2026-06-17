import SwiftUI

/// A tappable address row. The actual "open in Maps" behavior is injected by the app (the detail
/// feature owns `MapsOpening`), keeping DesignSystem platform-agnostic.
public struct AddressLink: View {
    private let address: String
    private let action: () -> Void

    public init(address: String, action: @escaping () -> Void) {
        self.address = address
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Label {
                Text(address)
                    .multilineTextAlignment(.leading)
            } icon: {
                Image(systemName: "mappin.and.ellipse")
            }
            .font(Typography.body)
        }
        .accessibilityHint(Text("Opens in Maps", bundle: .module))
    }
}
