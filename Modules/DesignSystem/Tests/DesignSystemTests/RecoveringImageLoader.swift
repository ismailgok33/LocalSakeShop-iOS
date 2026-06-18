import DesignSystem
import SwiftUI

/// A deterministic `ImageLoading` test double that fails the first `failures` loads, then succeeds —
/// exercising `RemoteImageView.resolvedPhase`'s one-shot auto-retry recovery path. An `actor` so the
/// call counter mutates safely across the `async` boundary without `@unchecked Sendable`.
actor RecoveringImageLoader: ImageLoading {
    private var remainingFailures: Int
    private let success: Image

    init(failures: Int, success: Image) {
        remainingFailures = failures
        self.success = success
    }

    func load(_: URL) async -> Image? {
        if remainingFailures > 0 {
            remainingFailures -= 1
            return nil
        }
        return success
    }
}
