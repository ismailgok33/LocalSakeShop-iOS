import Foundation
import SakeDomain
@testable import SakeData

/// In-memory ``FileStore`` double for SakeData's own tests. Lives here (not in `SakeTestSupport`) because
/// it references the package-internal `FileStore`, and `SakeTestSupport` cannot import SakeData without a
/// package cycle (SakeData already depends on SakeTestSupport for fixtures).
///
/// Lock-guarded: unlike the single-task doubles, this one is written by the repository's *background*
/// revalidation task while a test reads it — genuine concurrent access — so `@unchecked Sendable` is only
/// safe with the lock.
final class InMemoryFileStore: FileStore, @unchecked Sendable {
    private let lock = NSLock()
    private var storage: [URL: Data]

    init(storage: [URL: Data] = [:]) {
        self.storage = storage
    }

    func read(from url: URL) throws -> Data? {
        lock.lock()
        defer { lock.unlock() }
        return storage[url]
    }

    func write(_ data: Data, to url: URL) throws {
        lock.lock()
        defer { lock.unlock() }
        storage[url] = data
    }
}

extension LocalShopDataSource {
    /// An empty, in-memory-backed local store for tests — no real filesystem, starts empty.
    static func inMemory() -> LocalShopDataSource {
        LocalShopDataSource(fileStore: InMemoryFileStore(), fileURL: URL(fileURLWithPath: "/shops.json"))
    }
}
