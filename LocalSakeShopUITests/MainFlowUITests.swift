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

    /// Verifies the two *interpolated* VoiceOver strings actually resolve to Japanese at runtime — the
    /// star rating ("%@ out of %lld stars") and the detail photo ("Photo of %@"). These labels are not
    /// rendered text (snapshots can't catch them), so this is their definitive check + regression guard.
    @MainActor
    func test_interpolatedAccessibilityLabels_localizeToJapanese() {
        let app = XCUIApplication()
        app.launchArguments = ["--uitests", "-AppleLanguages", "(ja)", "-AppleLocale", "ja_JP"]
        app.launch()

        // The combined row label includes the star-rating label; in Japanese it reads "…つ星…".
        let kadodeRow = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Kadode")).firstMatch
        XCTAssertTrue(kadodeRow.waitForExistence(timeout: 10), "Kadode row should exist")
        XCTAssertTrue(
            kadodeRow.label.contains("つ星"),
            "Star-rating a11y label should be Japanese (…つ星…); got: \(kadodeRow.label)"
        )
        kadodeRow.tap()

        // The detail hero image label "Photo of <name>" should read "…の写真" in Japanese.
        let japanesePhotoLabel = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", "の写真")).firstMatch
        XCTAssertTrue(
            japanesePhotoLabel.waitForExistence(timeout: 5),
            "Detail photo a11y label should be Japanese (…の写真)"
        )
    }
}
