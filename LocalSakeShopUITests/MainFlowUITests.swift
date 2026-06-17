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
}
