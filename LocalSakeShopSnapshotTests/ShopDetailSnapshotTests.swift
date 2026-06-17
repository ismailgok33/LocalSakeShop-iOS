import SakeDomain
import ShopDetailFeature
import SwiftUI
import XCTest

/// Full-screen baselines for `ShopDetailView` (fulfils shop-detail.md's M6-deferred snapshot tests).
/// Fixtures use a `nil` picture so the hero image is the deterministic placeholder; the website button
/// is present for one shop and hidden for the other.
@MainActor
final class ShopDetailSnapshotTests: XCTestCase {
    private let phoneSize = CGSize(width: 390, height: 844)

    func test_detail_rendersAllFields() {
        assertViewSnapshot(detailScreen(for: DetailSnapshotFixture.withWebsite), size: phoneSize)
    }

    func test_detail_nilPicture_noWebsite_showsPlaceholderHidesWebsiteButton() {
        assertViewSnapshot(detailScreen(for: DetailSnapshotFixture.withoutWebsite), size: phoneSize)
    }

    /// R4.3: the detail screen at the largest accessibility Dynamic Type size — CJK title, description,
    /// and the address link wrap to multiple lines inside the ScrollView without truncating.
    func test_detail_dynamicTypeAccessibilityXXXL_noTruncation() {
        assertViewSnapshot(
            detailScreen(for: DetailSnapshotFixture.withWebsite).dynamicTypeSize(.accessibility5),
            size: phoneSize
        )
    }

    private func detailScreen(for shop: SakeShop) -> some View {
        let viewModel = ShopDetailViewModel(shop: shop, mapsOpener: NoopMapsOpener(), webOpener: NoopWebOpener())
        return NavigationStack { ShopDetailView(viewModel: viewModel) }
    }
}
