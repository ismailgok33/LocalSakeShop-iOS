import SwiftUI

/// A list row: title, subtitle, and a star rating. Domain-agnostic — takes primitives, not entities.
public struct ShopRowView: View {
    private let title: String
    private let subtitle: String
    private let rating: Double

    public init(title: String, subtitle: String, rating: Double) {
        self.title = title
        self.subtitle = subtitle
        self.rating = rating
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(title)
                .font(Typography.headline)
                .foregroundStyle(SemanticColor.primaryText)
            Text(subtitle)
                .font(Typography.caption)
                .foregroundStyle(SemanticColor.secondaryText)
            StarRatingView(rating: rating)
        }
        .padding(.vertical, Spacing.xs)
    }
}
