/// Coordinates the single in-flight background revalidation for stale-while-revalidate reads (ADR-0008),
/// so a read can return cached data immediately while the refresh runs. Concurrent triggers are
/// coalesced — a refresh already running is not stacked. The in-flight task is exposed via ``drain()``
/// so tests can await it deterministically; production code never needs to (the refresh is
/// fire-and-forget by design).
actor Revalidator {
    private var inFlight: Task<Void, Never>?

    /// Starts `operation` in the background unless a refresh is already running. Returns immediately.
    func revalidate(_ operation: @escaping @Sendable () async -> Void) {
        guard inFlight == nil else { return }
        inFlight = Task { [weak self] in
            await operation()
            await self?.finish()
        }
    }

    private func finish() {
        inFlight = nil
    }

    /// Test seam: await the in-flight refresh to completion (a no-op when idle).
    func drain() async {
        await inFlight?.value
    }
}
