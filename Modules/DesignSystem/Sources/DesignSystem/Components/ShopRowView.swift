import SwiftUI

/// A list row: title, subtitle, a rating badge, and a disclosure chevron. Domain-agnostic — takes
/// primitives, not entities. At accessibility Dynamic Type sizes it switches to a vertical layout so the
/// title/subtitle keep full width and never truncate (R4.3); otherwise the badge + chevron sit trailing.
public struct ShopRowView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private let title: String
    private let subtitle: String
    private let rating: Double

    public init(title: String, subtitle: String, rating: Double) {
        self.title = title
        self.subtitle = subtitle
        self.rating = rating
    }

    public var body: some View {
        layout
            .padding(.vertical, Spacing.xs)
    }

    @ViewBuilder
    private var layout: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                titleAndSubtitle
                HStack(spacing: Spacing.sm) {
                    RatingBadge(rating: rating)
                    Spacer(minLength: Spacing.sm)
                    chevron
                }
            }
        } else {
            HStack(alignment: .center, spacing: Spacing.md) {
                titleAndSubtitle
                Spacer(minLength: Spacing.sm)
                RatingBadge(rating: rating)
                chevron
            }
        }
    }

    private var titleAndSubtitle: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(title)
                .font(Typography.headline)
                .foregroundStyle(SemanticColor.primaryText)
            Text(subtitle)
                .font(Typography.caption)
                .foregroundStyle(SemanticColor.secondaryText)
        }
    }

    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(Typography.caption)
            .fontWeight(.semibold)
            .foregroundStyle(SemanticColor.secondaryText)
            .accessibilityHidden(true)
    }
}
