import Foundation

/// Pure star-rating math and accessibility text. Tested without rendering, reused by the views.
public enum StarRating {
    /// Fill fraction (0...1) for each of `total` stars, given a `rating` in 0...total.
    public static func fills(for rating: Double, outOf total: Int = 5) -> [Double] {
        let clamped = min(max(rating, 0), Double(total))
        return (0 ..< total).map { index in
            min(max(clamped - Double(index), 0), 1)
        }
    }

    /// VoiceOver label, e.g. "4 out of 5 stars" or "4.3 out of 5 stars".
    public static func accessibilityLabel(for rating: Double, outOf total: Int = 5) -> String {
        let clamped = min(max(rating, 0), Double(total))
        let formatted = clamped.rounded() == clamped
            ? String(Int(clamped))
            : String(format: "%.1f", clamped)
        return "\(formatted) out of \(total) stars"
    }
}
