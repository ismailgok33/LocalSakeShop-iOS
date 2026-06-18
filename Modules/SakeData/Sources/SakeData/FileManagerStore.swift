import Foundation

/// The production ``FileStore``: reads and writes through `FileManager` / `Data`. Stateless, so it is
/// trivially `Sendable`; a write is atomic, and a read of a missing file returns `nil` rather than
/// throwing, so a never-written cache reads as "empty" instead of an error.
struct FileManagerStore: FileStore {
    func read(from url: URL) throws -> Data? {
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        return try Data(contentsOf: url)
    }

    func write(_ data: Data, to url: URL) throws {
        let directory = url.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try data.write(to: url, options: .atomic)
    }
}
