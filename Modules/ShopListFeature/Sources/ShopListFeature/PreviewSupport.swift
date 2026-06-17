#if DEBUG
    import Foundation
    import SakeDomain

    /// Preview-only fixtures and a deterministic repository so each `#Preview` can pin a `ViewState`
    /// without touching the network. Compiled only in DEBUG, so it never ships and stays out of the
    /// module's public surface.
    enum PreviewSupport {
        static let sampleShops: [SakeShop] = [
            makeShop(
                name: "信州スシサカバ 寿しなの",
                address: "〒380-0824 長野県長野市南長野南石堂町 1421",
                rating: 4.0,
                latitude: 36.644257,
                longitude: 138.18668
            ),
            makeShop(
                name: "Kadode",
                address: "〒380-0824 長野県長野市南長野南石堂町 1421",
                rating: 4.4,
                latitude: 36.648273,
                longitude: 138.18724
            )
        ]

        private static func makeShop(
            name: String,
            address: String,
            rating: Double,
            latitude: Double,
            longitude: Double
        ) -> SakeShop {
            let coordinate = Coordinate(latitude: latitude, longitude: longitude)
            let fallbackURL = URL(string: "https://maps.example") ?? URL(filePath: "/")
            return SakeShop(
                id: SakeShop.synthesizedID(name: name, coordinate: coordinate),
                name: name,
                description: "A sake shop in Nagano.",
                pictureURL: nil,
                rating: rating,
                address: address,
                coordinate: coordinate,
                googleMapsURL: fallbackURL,
                websiteURL: nil
            )
        }
    }

    /// Deterministic repository for previews: returns a fixed outcome with no async work of substance.
    /// `.pending` never returns, which keeps the loading preview on its loading surface.
    struct PreviewShopRepository: SakeShopRepository {
        enum Outcome {
            case pending
            case success([SakeShop])
            case failure(SakeError)
        }

        let outcome: Outcome

        func shops() async throws -> [SakeShop] {
            switch outcome {
            case .pending:
                try await Task.sleep(for: .seconds(60))
                return []
            case let .success(shops):
                return shops
            case let .failure(error):
                throw error
            }
        }
    }
#endif
