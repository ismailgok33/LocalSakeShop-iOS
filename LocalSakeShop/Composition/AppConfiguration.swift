import Foundation
import Networking

/// Static configuration for the app's remote data source.
///
/// The shops feed is hosted over HTTPS (a public gist mirroring the canonical `shops.json`); the app
/// fetches ``remoteEndpoint`` against ``remoteShopsBaseURL``. A fetch failure degrades to SakeData's
/// bundled copy (ADR-0002), so a misconfigured URL never crashes the app — hence the base URL is
/// modelled as an optional rather than force-unwrapped (CLAUDE.md rule 4).
enum AppConfiguration {
    /// Base URL of the hosted shops feed.
    static let remoteShopsBaseURL: URL? = URL(string: remoteShopsBaseURLString)

    /// The shops resource, resolved against ``remoteShopsBaseURL``.
    static let remoteEndpoint = Endpoint(path: "shops.json", headers: ["Accept": "application/json"])

    private static let remoteShopsBaseURLString =
        "https://gist.githubusercontent.com/ismailgok33/0e23c0c83f2b1f6e595b707d688f6830/raw/"
}
