import Testing
@testable import DesignSystem

struct StarRatingTests {
    @Test func test_fills_partialRating_distributesAcrossStars() {
        #expect(StarRating.fills(for: 4.5) == [1, 1, 1, 1, 0.5])
    }

    @Test func test_fills_clampsOutOfRange() {
        #expect(StarRating.fills(for: 9) == [1, 1, 1, 1, 1])
        #expect(StarRating.fills(for: -3) == [0, 0, 0, 0, 0])
    }

    @Test func test_accessibilityLabel_wholeAndFractional() {
        #expect(StarRating.accessibilityLabel(for: 4) == "4 out of 5 stars")
        #expect(StarRating.accessibilityLabel(for: 4.3) == "4.3 out of 5 stars")
    }
}
