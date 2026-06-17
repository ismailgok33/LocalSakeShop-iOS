import DesignSystem
import Foundation
import SakeDomain

/// Maps the domain error taxonomy (`SakeError`) onto a presentation-ready `UserFacingError`.
/// The feature layer owns this translation because it is the only layer that knows *both* the domain
/// errors and the UI's error model. Messages use `String(localized:)` so they are String-Catalog-ready
/// (the Japanese catalog lands in M7). Every case is retryable: loading the shop list is always safe to
/// re-attempt.
extension UserFacingError {
    init(sakeError: SakeError) {
        let message = switch sakeError {
        case .offline:
            String(
                localized: "No internet connection",
                bundle: .module,
                comment: "Shown when the shop list can't load because the device is offline."
            )
        case .server:
            String(
                localized: "The server had a problem",
                bundle: .module,
                comment: "Shown when the shop list can't load because the server returned an error."
            )
        case .decoding:
            String(
                localized: "Couldn't load the shops",
                bundle: .module,
                comment: "Shown when the shop list response can't be parsed."
            )
        case .unknown:
            String(
                localized: "Something went wrong",
                bundle: .module,
                comment: "Generic fallback shown when the shop list fails for an unknown reason."
            )
        }
        self.init(message: message, isRetryable: true)
    }
}
