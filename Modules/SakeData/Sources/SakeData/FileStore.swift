import Foundation

/// A minimal read/write-`Data`-at-a-`URL` seam, injected into ``LocalShopDataSource`` so the disk-backed
/// cache (ADR-0008) is unit-testable without touching the real filesystem. The production implementation
/// is ``FileManagerStore``; tests substitute an in-memory double.
protocol FileStore: Sendable {
    /// The data stored at `url`, or `nil` when nothing has been written there yet.
    func read(from url: URL) throws -> Data?
    /// Writes `data` to `url`, creating intermediate directories as needed.
    func write(_ data: Data, to url: URL) throws
}
