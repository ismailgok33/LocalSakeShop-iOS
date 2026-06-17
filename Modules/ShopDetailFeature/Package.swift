// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ShopDetailFeature",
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
            dependencies: ["SakeDomain", "DesignSystem"]
        ),
        .testTarget(
            name: "ShopDetailFeatureTests",
            dependencies: ["ShopDetailFeature"]
        )
    ]
)
