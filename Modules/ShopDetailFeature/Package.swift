// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ShopDetailFeature",
    defaultLocalization: "en",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "ShopDetailFeature", targets: ["ShopDetailFeature"])
    ],
    dependencies: [
        .package(path: "../SakeDomain"),
        .package(path: "../DesignSystem")
    ],
    targets: [
        .target(
            name: "ShopDetailFeature",
            dependencies: ["SakeDomain", "DesignSystem"],
            resources: [.process("Localizable.xcstrings")]
        ),
        .testTarget(
            name: "ShopDetailFeatureTests",
            dependencies: ["ShopDetailFeature"]
        )
    ]
)
