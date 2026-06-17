// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ShopListFeature",
    defaultLocalization: "en",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "ShopListFeature", targets: ["ShopListFeature"])
    ],
    dependencies: [
        .package(path: "../SakeDomain"),
        .package(path: "../DesignSystem"),
        .package(path: "../SakeTestSupport")
    ],
    targets: [
        .target(
            name: "ShopListFeature",
            dependencies: ["SakeDomain", "DesignSystem"],
            resources: [.process("Localizable.xcstrings")]
        ),
        .testTarget(
            name: "ShopListFeatureTests",
            dependencies: ["ShopListFeature", "SakeTestSupport"]
        )
    ]
)
