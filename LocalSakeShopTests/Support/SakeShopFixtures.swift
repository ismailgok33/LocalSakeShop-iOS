import Foundation
import SakeDomain

/// Builds `SakeShop` values for the App target's tests via the domain's public initializer (not
/// decoding), so the App test target needs no SakeData internals. Defaults model the real "Kadode"
/// shop from `shops.sample.json`; override `id`/`name`/`website` to exercise identity and presence.
enum SakeShopFixtures {
    static func make(
        id: String = "kadode-36.64827-138.18724",
        name: String = "Kadode",
        picture: String? = "https://rimage.hitosara.com/gg/image/0004030762/0004030762I1.webp",
        website: String? = "https://hitosara.com/0004030762/"
    ) -> SakeShop {
        SakeShop(
            id: id,
            name: name,
            description: "Japanese restaurant with high-quality sake.",
            pictureURL: picture.flatMap(URL.init(string:)),
            rating: 4.4,
            address: "〒380-0824 長野県長野市南長野南石堂町 1421",
            coordinate: Coordinate(latitude: 36.648273, longitude: 138.18724),
            googleMapsURL: URL(string: "https://maps.app.goo.gl/4z71FzXNYYM5oT2GA") ?? URL(fileURLWithPath: "/"),
            websiteURL: website.flatMap(URL.init(string:))
        )
    }
}
