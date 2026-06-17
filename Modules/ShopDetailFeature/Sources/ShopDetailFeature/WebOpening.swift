import Foundation

/// Opens a URL in a web experience. Owned by the detail feature so opening is testable; the concrete
/// SafariServices-backed implementation (in-app Safari tab, falling back to the default browser) is the
/// App's job (M5) and stays out of this feature, keeping it free of SafariServices/UIKit imports.
public protocol WebOpening: Sendable {
    func open(_ url: URL)
}
