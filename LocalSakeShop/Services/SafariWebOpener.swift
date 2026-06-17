import SafariServices
import ShopDetailFeature
import UIKit

/// Concrete ``WebOpening`` for the App: presents the URL in an in-app `SFSafariViewController` tab,
/// falling back to the default browser. Keeps SafariServices/UIKit out of the feature layer
/// (`shop-detail.md`). Stateless, hence `Sendable`; presentation hops to the main actor.
struct SafariWebOpener: WebOpening {
    func open(_ url: URL) {
        Task { @MainActor in
            guard Self.isWebURL(url), let presenter = Self.topViewController() else {
                _ = await UIApplication.shared.open(url)
                return
            }
            presenter.present(SFSafariViewController(url: url), animated: true)
        }
    }

    /// `SFSafariViewController` accepts only `http`/`https`; anything else degrades to the default browser.
    private static func isWebURL(_ url: URL) -> Bool {
        switch url.scheme?.lowercased() {
        case "http", "https": true
        default: false
        }
    }

    /// The front-most presented view controller of the active foreground window scene, or `nil` if the
    /// UI isn't ready — in which case the caller falls back to the default browser.
    @MainActor
    private static func topViewController() -> UIViewController? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let windowScene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
        let window = windowScene?.windows.first { $0.isKeyWindow } ?? windowScene?.windows.first
        var top = window?.rootViewController
        while let presented = top?.presentedViewController {
            top = presented
        }
        return top
    }
}
