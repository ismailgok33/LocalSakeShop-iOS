import Foundation
import SakeDomain

/// Detail-screen fixtures with a `nil` picture, so `RemoteImageView` renders its deterministic
/// placeholder (the `url == nil` branch is synchronous — no async image load to race the snapshot).
/// One shop has a website (button shown), one doesn't (button hidden).
enum DetailSnapshotFixture {
    static let withWebsite = makeShop(name: "信州スシサカバ 寿しなの", website: "https://www.sushinano.com/")
    static let withoutWebsite = makeShop(name: "Midori Nagano", website: nil)

    private static func makeShop(name: String, website: String?) -> SakeShop {
        let coordinate = Coordinate(latitude: 36.644257, longitude: 138.18668)
        return SakeShop(
            id: SakeShop.synthesizedID(name: name, coordinate: coordinate),
            name: name,
            description: "A local sake shop with a variety of options and a knowledgeable staff.",
            pictureURL: nil,
            rating: 4.5,
            address: "〒380-0824 長野県長野市南長野南石堂町 1421",
            coordinate: coordinate,
            googleMapsURL: URL(string: "https://maps.app.goo.gl/x") ?? URL(filePath: "/"),
            websiteURL: website.flatMap(URL.init(string:))
        )
    }
}
