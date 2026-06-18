import DesignSystem
import SwiftUI
import XCTest

/// Pixel baselines for the reusable DesignSystem components (ADR-0004). `RemoteImageView`'s synchronous
/// **empty** (`url == nil`) "No photo" state is covered here; its async **loaded** and **failed** states
/// can't be captured deterministically under a synchronous snapshot (ADR-0004) and are simulator-verified.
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
            size: CGSize(width: 360, height: 640)
        )
    }

    /// `RemoteImageView`'s deterministic **empty** ("No photo") state — `url == nil` renders synchronously.
    /// The loaded and failed states depend on the async load and are simulator-verified (ADR-0004).
    func test_remoteImageView_empty_showsNoPhotoPlaceholder() {
        assertViewSnapshot(
            RemoteImageView(url: nil).frame(width: 320, height: 180),
            size: CGSize(width: 320, height: 180)
        )
    }

    /// The list loading **skeleton** — redacted placeholder rows (deterministic; `.redacted` is synchronous).
    func test_shopListSkeleton_rendersRedactedRows() {
        assertViewSnapshot(ShopListSkeleton(rowCount: 4), size: CGSize(width: 360, height: 400))
    }
}
