import SwiftUI

/// A compact rating pill, e.g. "4.5 ★".
public struct RatingBadge: View {
    private let rating: Double

    public init(rating: Double) {
        self.rating = rating
    }

    public var body: some View {
        HStack(spacing: Spacing.xs) {
            Text(String(format: "%.1f", rating))
                .font(Typography.caption)
            Image(systemName: "star.fill")
        }
        .foregroundStyle(SemanticColor.star)
        .padding(.horizontal, Spacing.sm)
        .padding(.vertical, Spacing.xs)
        .background(SemanticColor.surface, in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(StarRating.accessibilityLabel(for: rating))
    }
}
