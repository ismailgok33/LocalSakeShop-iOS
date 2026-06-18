import Foundation
import SwiftUI
import Testing
@testable import DesignSystem

/// Unit tests for `RemoteImageView.resolvedPhase` — the pure load + one-shot-retry decision, exercised
/// deterministically with stubbed loaders (no view, no network, no async-snapshot flakiness).
struct ImageLoadPhaseTests {
    private static let imageURL = URL(string: "stub://image")

    @Test func test_resolvedPhase_successfulLoad_returnsLoaded() async throws {
        let url = try #require(Self.imageURL)
        let phase = await RemoteImageView.resolvedPhase(
            url: url,
            loader: ConstantImageLoader(result: Image(systemName: "photo")),
            retryDelay: .zero
        )
        guard case .loaded = phase else {
            Issue.record("expected .loaded")
            return
        }
    }

    @Test func test_resolvedPhase_persistentFailure_returnsFailed() async throws {
        let url = try #require(Self.imageURL)
        let phase = await RemoteImageView.resolvedPhase(
            url: url,
            loader: ConstantImageLoader(result: nil),
            retryDelay: .zero
        )
        guard case .failed = phase else {
            Issue.record("expected .failed")
            return
        }
    }

    @Test func test_resolvedPhase_transientFailureThenSuccess_recoversToLoaded() async throws {
        let url = try #require(Self.imageURL)
        let loader = RecoveringImageLoader(failures: 1, success: Image(systemName: "photo"))
        let phase = await RemoteImageView.resolvedPhase(url: url, loader: loader, retryDelay: .zero)
        guard case .loaded = phase else {
            Issue.record("expected .loaded after one retry")
            return
        }
    }

    /// A fresh resolve after a failure re-invokes the loader and can recover — the logic behind the
    /// failed state's Retry control (its tap re-runs this load path). Backs R2.6's re-attempt acceptance.
    @Test func test_resolvedPhase_freshAttemptAfterFailure_reattemptsAndRecovers() async throws {
        let url = try #require(Self.imageURL)
        // Fails both attempts of the first resolve (→ .failed), then succeeds on the next attempt.
        let loader = RecoveringImageLoader(failures: 2, success: Image(systemName: "photo"))

        let firstResolve = await RemoteImageView.resolvedPhase(url: url, loader: loader, retryDelay: .zero)
        guard case .failed = firstResolve else {
            Issue.record("expected .failed after two failed attempts")
            return
        }

        let retry = await RemoteImageView.resolvedPhase(url: url, loader: loader, retryDelay: .zero)
        guard case .loaded = retry else {
            Issue.record("expected .loaded when the Retry re-attempt succeeds")
            return
        }
    }
}
