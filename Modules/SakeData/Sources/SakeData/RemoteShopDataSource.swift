import Foundation
import Networking
import SakeDomain

/// Fetches shops over HTTP, decodes the wire payload, and maps it to domain entities.
///
/// Transport failures surface as `HTTPError`; payload failures as `DecodingError`. Both are mapped to
/// the domain's `SakeError` upstream in ``DefaultSakeShopRepository`` — this type stays transport-honest
/// and lets those errors propagate.
public struct RemoteShopDataSource: ShopDataSource {
    private let client: any HTTPClient
    private let baseURL: URL
    private let endpoint: Endpoint
    private let decoder: JSONDecoder

    public init(
        client: any HTTPClient,
        baseURL: URL,
        endpoint: Endpoint = Endpoint(path: "shops.json", headers: ["Accept": "application/json"]),
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.client = client
        self.baseURL = baseURL
        self.endpoint = endpoint
        self.decoder = decoder
    }

    public func load() async throws -> [SakeShop] {
        let request = try endpoint.request(baseURL: baseURL)
        let response = try await client.send(request)
        guard (200 ..< 300).contains(response.status) else {
            throw HTTPError.status(response.status)
        }
        let dtos = try decoder.decode([ShopDTO].self, from: response.data)
        return try ShopMapper.map(dtos)
    }
}
