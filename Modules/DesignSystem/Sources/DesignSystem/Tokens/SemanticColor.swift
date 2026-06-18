import SwiftUI
#if canImport(UIKit)
    import UIKit
#elseif canImport(AppKit)
    import AppKit
#endif

/// Semantic colors, mapped to adaptive system colors (light/dark, cross-platform).
public enum SemanticColor {
    public static let primaryText = Color.primary
    public static let secondaryText = Color.secondary
    /// Star / rating tint. Reuses the AA-tuned `accent` amber: bright `Color.yellow` fails WCAG 1.4.3 /
    /// 1.4.11 contrast on the near-white rating surfaces (~1.3–1.5:1); the amber clears AA (~5.9:1 on white).
    public static let star = accent
    public static let surface = Color.gray.opacity(0.12)
    public static let destructive = Color.red

    /// Warm sake-amber brand accent — a deep amber (#8B5A00) in light mode and a brighter gold (#E2A93E)
    /// in dark mode. Both are tuned to meet WCAG AA contrast as tinted text/controls in their mode (a
    /// single fixed amber can't: it fails contrast on a dark background), so the accent is adaptive.
    public static let accent: Color = {
        #if canImport(UIKit)
            return Color(uiColor: UIColor { traits in
                traits.userInterfaceStyle == .dark ? .sakeAmberDark : .sakeAmberLight
            })
        #elseif canImport(AppKit)
            return Color(nsColor: NSColor(name: nil) { appearance in
                appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? .sakeAmberDark : .sakeAmberLight
            })
        #else
            return Color(red: 0.545, green: 0.353, blue: 0.0)
        #endif
    }()
}

#if canImport(UIKit)
    private extension UIColor {
        static let sakeAmberLight = UIColor(red: 0.545, green: 0.353, blue: 0.0, alpha: 1)
        static let sakeAmberDark = UIColor(red: 0.886, green: 0.663, blue: 0.243, alpha: 1)
    }

#elseif canImport(AppKit)
    private extension NSColor {
        static let sakeAmberLight = NSColor(red: 0.545, green: 0.353, blue: 0.0, alpha: 1)
        static let sakeAmberDark = NSColor(red: 0.886, green: 0.663, blue: 0.243, alpha: 1)
    }
#endif
