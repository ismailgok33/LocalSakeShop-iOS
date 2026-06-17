import Foundation

/// Test fixtures derived from the real sample payload (`tech_specs/data/shops.sample.json`).
/// Provides the raw wire payload so SakeData decoding tests exercise the actual edge cases:
/// a `null` picture (Midori), an `http://` Bing image, a `.webp` image, an `http://` website,
/// the `[lat,lng]` coordinates array, and CJK names.
public enum ShopFixtures {
    public static let sampleJSONData = Data(sampleJSON.utf8)

    private static let sampleJSON = """
    [
      {
        "name": "信州スシサカバ 寿しなの",
        "description": "Sushi bar with a variety of sake options.",
        "picture": "http://ts1.mm.bing.net/th?id=OIP.GURnZicaENMLYBMZN9k1LwHaFS&pid=15.1",
        "rating": 4.0,
        "address": "〒380-0824 長野県長野市南長野南石堂町 1421",
        "coordinates": [36.644257, 138.18668],
        "google_maps_link": "https://maps.app.goo.gl/4fYMDSfNd6ocsDwt6",
        "website": "https://www.sushinano.com/"
      },
      {
        "name": "長野県酒類販売(株)",
        "description": "Wholesale sake distributor.",
        "picture": "https://www.nagano-sake.com/common/images/front/drinks-xxl@2x.jpg",
        "rating": 4.2,
        "address": "〒380-0835 長野県長野市新田町 1464",
        "coordinates": [36.629883, 138.21141],
        "google_maps_link": "https://maps.app.goo.gl/wRD6LRQc7Ct9QXMG8",
        "website": "http://www.nagano-sake.com/"
      },
      {
        "name": "Kadode",
        "description": "Japanese restaurant with high-quality sake.",
        "picture": "https://rimage.hitosara.com/gg/image/0004030762/0004030762I1_1024x767y.webp",
        "rating": 4.4,
        "address": "〒380-0824 長野県長野市南長野南石堂町 1421",
        "coordinates": [36.648273, 138.18724],
        "google_maps_link": "https://maps.app.goo.gl/4z71FzXNYYM5oT2GA",
        "website": "https://hitosara.com/0004030762/"
      },
      {
        "name": "Midori Nagano",
        "description": "Shopping center with a variety of sake shops.",
        "picture": null,
        "rating": 4.0,
        "address": "〒380-0824 長野県長野市南長野南石堂町 1421",
        "coordinates": [36.64396, 138.18893],
        "google_maps_link": "https://maps.app.goo.gl/yPqYieSzdpkyCSd98",
        "website": "https://www.eki-midori.com/nagano/"
      }
    ]
    """
}
