import Foundation
import SakeDomain

/// Disk-backed local store (Tier 1, ADR-0008): persists the mapped shops as a single JSON file in
/// `Caches/`, so the last successful fetch survives relaunch and is shown instantly on the next cold
/// start — closing the gap where the process-lifetime `ShopCache` alone fell back to the bundled seed.
///
/// `Caches/` is disposable by design, so the store is **self-healing**: a missing file throws
/// ``LocalShopStoreError/empty`` and an unreadable one throws a decoding error — in both cases the
/// repository simply re-seeds from the bundled snapshot. There is no schema to migrate.
public struct LocalShopDataSource: PersistentShopDataSource {
    private let fileStore: any FileStore
    private let fileURL: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    /// Persists to `Caches/LocalSakeShop/shops.json`.
    public init() {
        self.init(fileStore: FileManagerStore(), fileURL: Self.defaultFileURL())
    }

    /// Persists to a custom location — used by the App's UI-test seam to isolate an ephemeral cache so
    /// the offline run starts empty and never reads the real persisted data.
    public init(fileURL: URL) {
        self.init(fileStore: FileManagerStore(), fileURL: fileURL)
    }

    /// Test-facing initializer: injects a `FileStore` so tests run without the real filesystem.
    init(
        fileStore: any FileStore,
        fileURL: URL,
        encoder: JSONEncoder = JSONEncoder(),
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.fileStore = fileStore
        self.fileURL = fileURL
        self.encoder = encoder
        self.decoder = decoder
    }

    public func load() async throws -> [SakeShop] {
        guard let data = try fileStore.read(from: fileURL) else {
            throw LocalShopStoreError.empty
        }
        return try decoder.decode([PersistedShop].self, from: data).map(\.shop)
    }

    public func save(_ shops: [SakeShop]) async throws {
        let data = try encoder.encode(shops.map(PersistedShop.init))
        try fileStore.write(data, to: fileURL)
    }

    /// `Caches/LocalSakeShop/shops.json`, falling back to the temporary directory if the caches URL is
    /// unavailable, so the production initializer never force-unwraps (CLAUDE.md rule 4).
    static func defaultFileURL() -> URL {
        let base = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return base
            .appendingPathComponent("LocalSakeShop", isDirectory: true)
            .appendingPathComponent("shops.json", isDirectory: false)
    }

    /// Thrown by ``load()`` when nothing has been persisted yet — the repository treats it as a cache
    /// miss and seeds from the bundled snapshot.
    enum LocalShopStoreError: Error, Equatable {
        case empty
    }
}
