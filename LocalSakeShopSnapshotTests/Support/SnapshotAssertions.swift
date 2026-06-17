import SnapshotTesting
import SwiftUI
import XCTest

/// Renders a SwiftUI view in a light-appearance hosting controller at a fixed size and asserts it
/// against the committed baseline. `precision`/`perceptualPrecision` < 1 tolerate sub-pixel
/// anti-aliasing differences without masking real layout regressions.
@MainActor
func assertViewSnapshot(
    _ view: some View,
    size: CGSize,
    file: StaticString = #filePath,
    testName: String = #function,
    line: UInt = #line
) {
    let host = UIHostingController(rootView: view)
    host.overrideUserInterfaceStyle = .light
    host.view.frame = CGRect(origin: .zero, size: size)
    host.view.backgroundColor = .systemBackground
    assertSnapshot(
        of: host,
        as: .image(precision: 0.98, perceptualPrecision: 0.98),
        file: file,
        testName: testName,
        line: line
    )
}
