import XCTest

/// End-to-end main flow on the simulator: launch with bundled (deterministic) data, load the list,
/// drill into a shop's detail, and navigate back. Launched with `--uitests` so the app uses the
/// offline bundled source (no network), keeping the flow deterministic — see `LaunchArgument`.
final class MainFlowUITests: XCTestCase {
    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    @MainActor
    func test_listLoads_tapRow_showsDetail_thenBack() {
        let app = XCUIApplication()
        app.launchArguments = ["--uitests"]
        app.launch()

        // 1. The list screen loads (bundled data is deterministic + offline).
        XCTAssertTrue(
            app.navigationBars["Sake Shops"].waitForExistence(timeout: 10),
            "Shop list should appear"
        )

        // 2. Tap the deterministic "Kadode" row (3rd shop in the bundled payload).
        let kadodeRow = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Kadode")).firstMatch
        XCTAssertTrue(kadodeRow.waitForExistence(timeout: 5), "Kadode row should exist")
        kadodeRow.tap()

        // 3. The detail screen shows the shop name.
        XCTAssertTrue(
            app.staticTexts["Kadode"].waitForExistence(timeout: 5),
            "Detail should show the shop name"
        )

        // 4. Back returns to the list.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(
            app.navigationBars["Sake Shops"].waitForExistence(timeout: 5),
            "Back should return to the shop list"
        )
    }

    /// Verifies localized VoiceOver strings resolve to Japanese at runtime — both an *interpolated* label
    /// (the star rating "%@ out of %lld stars") and the image-state label. Uses **Midori Nagano**, whose
    /// `picture` is `null`, so the hero is the deterministic "No photo" empty state — no dependency on a
    /// live remote image loading. These labels aren't rendered text (snapshots can't catch them), so this
    /// is their definitive runtime check + regression guard.
    @MainActor
    func test_interpolatedAccessibilityLabels_localizeToJapanese() {
        let app = XCUIApplication()
        app.launchArguments = ["--uitests", "-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP"]
        app.launch()

        // The combined row label includes the interpolated star-rating label; in Japanese it reads "…つ星…".
        let midoriRow = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Midori Nagano")).firstMatch
        XCTAssertTrue(midoriRow.waitForExistence(timeout: 10), "Midori Nagano row should exist")
        XCTAssertTrue(
            midoriRow.label.contains("つ星"),
            "Star-rating a11y label should be Japanese (…つ星…); got: \(midoriRow.label)"
        )
        midoriRow.tap()

        // Midori Nagano has no picture → the "No photo" empty state, whose label reads "写真なし" in Japanese.
        let japaneseNoPhotoLabel = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", "写真なし")).firstMatch
        XCTAssertTrue(
            japaneseNoPhotoLabel.waitForExistence(timeout: 5),
            "No-photo a11y label should be Japanese (写真なし)"
        )
    }
}
