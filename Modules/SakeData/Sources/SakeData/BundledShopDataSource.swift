import Foundation
import SakeDomain

/// Reads shops from a `shops.json` bundled in this package's resources — the offline fallback when the
/// remote source and cache are both unavailable.
///
/// The public `init()` always reads `Bundle.module` (SPM's generated resource bundle), which is
/// `internal`, so it cannot appear in a public signature's default argument. Tests inject a custom
/// bundle/resource via the package-internal designated initializer.
public struct BundledShopDataSource: ShopDataSource {
    private let bundle: Bundle
    private let resourceName: String
    private let resourceExtension: String
    private let decoder: JSONDecoder

    /// Production initializer: reads the package's own bundled `shops.json`.
    public init() {
        self.init(bundle: .module)
    }

    /// Test-facing initializer: lets tests point at a missing resource or an alternate bundle.
    init(
        bundle: Bundle,
        resourceName: String = "shops",
        resourceExtension: String = "json",
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.bundle = bundle
        self.resourceName = resourceName
        self.resourceExtension = resourceExtension
        self.decoder = decoder
    }

    public func load() async throws -> [SakeShop] {
        guard let url = bundle.url(forResource: resourceName, withExtension: resourceExtension) else {
            throw BundledShopError.resourceMissing
        }
        let data = try Data(contentsOf: url)
        let dtos = try decoder.decode([ShopDTO].self, from: data)
        return try ShopMapper.map(dtos)
    }

    public enum BundledShopError: Error, Equatable {
        case resourceMissing
    }
}
