import Networking
import Testing
@testable import LocalSakeShop

struct AppConfigurationTests {
    @Test
    func test_appConfiguration_remoteURL_isHTTPS() throws {
        let baseURL = try #require(AppConfiguration.remoteShopsBaseURL)
        #expect(baseURL.scheme == "https")

        let request = try AppConfiguration.remoteEndpoint.request(baseURL: baseURL)
        #expect(request.url.scheme == "https")
        #expect(request.url.lastPathComponent == "shops.json")
    }
}
