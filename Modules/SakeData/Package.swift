// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SakeData",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "SakeData", targets: ["SakeData"])
    ],
    dependencies: [
        .package(path: "../SakeDomain"),
        .package(path: "../Networking"),
        .package(path: "../SakeTestSupport")
    ],
    targets: [
        .target(
            name: "SakeData",
            dependencies: ["SakeDomain", "Networking"],
            resources: [.copy("Resources/shops.json")]
        ),
        .testTarget(
            name: "SakeDataTests",
            dependencies: ["SakeData", "SakeTestSupport"]
        )
    ]
)
