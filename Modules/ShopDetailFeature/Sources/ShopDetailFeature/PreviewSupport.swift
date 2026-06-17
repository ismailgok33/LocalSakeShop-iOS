#if DEBUG
    import Foundation
    import SakeDomain

    /// Preview-only fixtures and no-op openers. Compiled only in DEBUG, so it never ships and stays out
    /// of the module's public surface.
    enum PreviewSupport {
        static let shopWithWebsite = makeShop(
            name: "信州スシサカバ 寿しなの",
            address: "〒380-0824 長野県長野市南長野南石堂町 1421",
            rating: 4.0,
            picture: "https://example.com/sushi.jpg",
            website: "https://www.sushinano.com/"
        )

        static let shopWithoutPictureOrWebsite = makeShop(
            name: "Midori Nagano",
            address: "〒380-0824 長野県長野市南長野南石堂町 1421",
            rating: 4.0,
            picture: nil,
            website: nil
        )

        private static func makeShop(
            name: String,
            address: String,
            rating: Double,
            picture: String?,
            website: String?
        ) -> SakeShop {
            let coordinate = Coordinate(latitude: 36.644257, longitude: 138.18668)
            let fallbackURL = URL(string: "https://maps.example") ?? URL(filePath: "/")
            return SakeShop(
                id: SakeShop.synthesizedID(name: name, coordinate: coordinate),
                name: name,
                description: "Sushi bar with a variety of sake options.",
                pictureURL: picture.flatMap(URL.init(string:)),
                rating: rating,
                address: address,
                coordinate: coordinate,
                googleMapsURL: fallbackURL,
                websiteURL: website.flatMap(URL.init(string:))
            )
        }
    }

    /// No-op `MapsOpening` for previews.
    struct PreviewMapsOpener: MapsOpening {
        func open(coordinate _: Coordinate, name _: String, fallbackURL _: URL) {}
    }

    /// No-op `WebOpening` for previews.
    struct PreviewWebOpener: WebOpening {
        func open(_: URL) {}
    }
#endif
