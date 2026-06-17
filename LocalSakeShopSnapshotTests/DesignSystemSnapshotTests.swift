import DesignSystem
import SwiftUI
import XCTest

/// Pixel baselines for the reusable, synchronous DesignSystem components (ADR-0004). The
/// async `RemoteImageView` is intentionally excluded here — its loaded state can't be captured
/// deterministically under a synchronous snapshot; its placeholder is covered via `ShopDetailView`.
@MainActor
final class DesignSystemSnapshotTests: XCTestCase {
    func test_starRatingView_fractionalRating() {
        assertViewSnapshot(StarRatingView(rating: 4.5).padding(), size: CGSize(width: 200, height: 48))
    }

    func test_shopRowView_nameAddressRating() {
        assertViewSnapshot(
            ShopRowView(
                title: "信州スシサカバ 寿しなの",
                subtitle: "〒380-0824 長野県長野市南長野南石堂町 1421",
                rating: 4.0
            ).padding(),
            size: CGSize(width: 360, height: 112)
        )
    }

    func test_ratingBadge_rendersRating() {
        assertViewSnapshot(RatingBadge(rating: 4.5).padding(), size: CGSize(width: 120, height: 56))
    }

    func test_loadingView_rendersSpinnerAndLabel() {
        assertViewSnapshot(LoadingView(), size: CGSize(width: 320, height: 200))
    }

    func test_emptyStateView_rendersMessage() {
        assertViewSnapshot(EmptyStateView(message: "No sake shops found"), size: CGSize(width: 320, height: 220))
    }

    func test_errorStateView_rendersMessageAndRetry() {
        assertViewSnapshot(
            ErrorStateView(message: "Couldn’t load shops. Check your connection and try again.") {},
            size: CGSize(width: 320, height: 260)
        )
    }

    /// R4.3: at the largest accessibility Dynamic Type size, a CJK shop row wraps rather than
    /// truncating — the baseline shows multi-line name + address with the rating still visible.
    func test_shopRowView_dynamicTypeAccessibilityXXXL_cjkNoTruncation() {
        assertViewSnapshot(
            ShopRowView(
                title: "信州スシサカバ 寿しなの",
                subtitle: "〒380-0824 長野県長野市南長野南石堂町 1421",
                rating: 4.0
            )
            .padding()
            .dynamicTypeSize(.accessibility5),
            size: CGSize(width: 360, height: 520)
        )
    }
}
