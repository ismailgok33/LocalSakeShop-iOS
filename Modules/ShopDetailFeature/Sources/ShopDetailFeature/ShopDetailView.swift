import DesignSystem
import SwiftUI

/// The shop-detail screen. Declarative and dumb: it renders the ViewModel's display values and routes
/// the two controls to the ViewModel's injected side-effects. Scrolls so long CJK text and large
/// Dynamic Type sizes never truncate.
public struct ShopDetailView: View {
    @State private var viewModel: ShopDetailViewModel

    public init(viewModel: ShopDetailViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                RemoteImageView(
                    url: viewModel.pictureURL,
                    contentDescription: String(
                        localized: "Photo of \(viewModel.name)",
                        bundle: .module,
                        comment: "Detail hero image VoiceOver label; %@ is the shop name."
                    )
                )
                .frame(maxWidth: .infinity)
                .frame(height: imageHeight)

                Text(viewModel.name)
                    .font(Typography.title)
                    .foregroundStyle(SemanticColor.primaryText)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)

                StarRatingView(rating: viewModel.rating)

                Text(viewModel.description)
                    .font(Typography.body)
                    .foregroundStyle(SemanticColor.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)

                AddressLink(address: viewModel.address) {
                    viewModel.openAddress()
                }

                if viewModel.hasWebsite {
                    WebsiteButton {
                        viewModel.openWebsite()
                    }
                }
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle(Text(verbatim: viewModel.name))
        #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private var imageHeight: CGFloat {
        Spacing.xl * detailImageHeightMultiplier
    }
}

/// Detail hero image height = 6 × the `xl` spacing token (kept token-derived so no raw size leaks).
private let detailImageHeightMultiplier: CGFloat = 6

#if DEBUG
    import SakeDomain

    @MainActor
    private func previewViewModel(_ shop: SakeShop) -> ShopDetailViewModel {
        ShopDetailViewModel(shop: shop, mapsOpener: PreviewMapsOpener(), webOpener: PreviewWebOpener())
    }

    #Preview("All fields") {
        NavigationStack {
            ShopDetailView(viewModel: previewViewModel(PreviewSupport.shopWithWebsite))
        }
    }

    #Preview("Nil picture, no website") {
        NavigationStack {
            ShopDetailView(viewModel: previewViewModel(PreviewSupport.shopWithoutPictureOrWebsite))
        }
    }
#endif
