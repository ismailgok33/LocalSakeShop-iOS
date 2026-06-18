import DesignSystem
import SwiftUI

/// A deterministic `ImageLoading` test double that always returns the same result — an image, or `nil`
/// to simulate a persistent load failure (e.g. a 404).
struct ConstantImageLoader: ImageLoading {
    let result: Image?

    func load(_: URL) async -> Image? {
        result
    }
}
