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

    /// Regression guard for the duplicate-search-bar bug: pulling to refresh, drilling into a detail,
    /// returning, and pulling to refresh again must leave **exactly one** search field. On iOS 26.2 the
    /// search host failed to reconcile across that sequence and SwiftUI installed a second search bar
    /// (the original then stopped accepting input). The invariant "never more than one search field"
    /// holds on every OS, so this fails on a regression and never false-fails where search collapses to a
    /// button (count 0). Note: the duplicate only manifested on iOS 26.2, so on iOS 26.5 this passes
    /// regardless — it earns its keep on the affected OS and against any re-introduced second `.searchable`.
    @MainActor
    func test_pullRefresh_navigateDetail_back_pullRefresh_keepsSingleSearchBar() {
        let app = XCUIApplication()
        app.launchArguments = ["--uitests"]
        app.launch()

        XCTAssertTrue(
            app.navigationBars["Sake Shops"].waitForExistence(timeout: 10),
            "Shop list should appear"
        )

        // 1. Pull to refresh on the loaded list.
        pullToRefresh(app)

        // 2. Drill into the deterministic "Kadode" row, then navigate back.
        let kadodeRow = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Kadode")).firstMatch
        XCTAssertTrue(kadodeRow.waitForExistence(timeout: 5), "Kadode row should exist")
        kadodeRow.tap()
        XCTAssertTrue(app.staticTexts["Kadode"].waitForExistence(timeout: 5), "Detail should show the shop name")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(
            app.navigationBars["Sake Shops"].waitForExistence(timeout: 5),
            "Back should return to the shop list"
        )

        // 3. Pull to refresh again — the sequence that duplicated the search bar on iOS 26.2.
        pullToRefresh(app)

        XCTAssertLessThanOrEqual(
            app.searchFields.count, 1,
            "Exactly one search bar must exist — a second indicates the iOS 26.2 reconciliation regression"
        )
    }

    /// Regression guard for the second (deterministic) repro: typing a search query, opening a filtered row,
    /// and returning must leave **exactly one** search field. On iOS 26.2 the active (bottom) field was
    /// cleared and a second one appeared at the top on the way back — the original then stopped accepting
    /// input. Typing is deterministic (no pull gesture), so this is the tighter guard of the two; like the
    /// other, the duplicate only manifests on iOS 26.2, so on iOS 26.5 it passes regardless.
    @MainActor
    func test_search_navigateDetail_back_keepsSingleSearchBar() {
        let app = XCUIApplication()
        app.launchArguments = ["--uitests"]
        app.launch()

        XCTAssertTrue(
            app.navigationBars["Sake Shops"].waitForExistence(timeout: 10),
            "Shop list should appear"
        )

        // 1. Filter the list down to the deterministic "Kadode" shop by typing into the search field.
        let searchField = app.searchFields.firstMatch
        XCTAssertTrue(searchField.waitForExistence(timeout: 5), "Search field should exist")
        searchField.tap()
        searchField.typeText("Kado")

        // 2. Open the filtered "Kadode" row, then navigate back.
        let kadodeRow = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Kadode")).firstMatch
        XCTAssertTrue(kadodeRow.waitForExistence(timeout: 5), "Filtered Kadode row should exist")
        kadodeRow.tap()
        XCTAssertTrue(app.staticTexts["Kadode"].waitForExistence(timeout: 5), "Detail should show the shop name")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(
            app.navigationBars["Sake Shops"].waitForExistence(timeout: 5),
            "Back should return to the shop list"
        )

        // 3. Returning from detail must not spawn a second search bar.
        XCTAssertLessThanOrEqual(
            app.searchFields.count, 1,
            "Exactly one search bar must exist after search → detail → back (iOS 26.2 duplicate-bar regression)"
        )
    }

    /// Pull-to-refresh via a downward drag in the list content area. Uses window-relative coordinates so it
    /// doesn't depend on the `List`'s backing element type, and the surrounding assertions don't require the
    /// refresh to actually fire — keeping the regression guard deterministic.
    @MainActor
    private func pullToRefresh(_ app: XCUIApplication) {
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.25))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.85))
        start.press(forDuration: 0.1, thenDragTo: end)
    }
}
