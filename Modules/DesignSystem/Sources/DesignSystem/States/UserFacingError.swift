/// A presentation-ready error: an already-localized, human-facing message plus whether a retry is
/// offered. Sake-agnostic — feature layers map their domain errors (e.g. `SakeError`) onto this, and
/// `ErrorStateView` renders it.
public struct UserFacingError: Error, Equatable, Sendable {
    public let message: String
    public let isRetryable: Bool

    public init(message: String, isRetryable: Bool = true) {
        self.message = message
        self.isRetryable = isRetryable
    }
}
