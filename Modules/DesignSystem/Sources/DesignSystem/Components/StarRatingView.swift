import SwiftUI

/// Displays a 0...5 star rating with partial fills and a single combined VoiceOver label.
public struct StarRatingView: View {
    private let rating: Double
    private let total: Int

    public init(rating: Double, outOf total: Int = 5) {
        self.rating = rating
        self.total = total
    }

    public var body: some View {
        HStack(spacing: Spacing.xs) {
            ForEach(Array(StarRating.fills(for: rating, outOf: total).enumerated()), id: \.offset) { _, fill in
                Image(systemName: symbol(for: fill))
            }
        }
        .foregroundStyle(SemanticColor.star)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(StarRating.accessibilityLabel(for: rating, outOf: total))
    }

    private func symbol(for fill: Double) -> String {
        if fill >= 1 { return "star.fill" }
        if fill <= 0 { return "star" }
        return "star.leadinghalf.filled"
    }
}
