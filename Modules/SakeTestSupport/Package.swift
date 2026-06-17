// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SakeTestSupport",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "SakeTestSupport", targets: ["SakeTestSupport"])
    ],
    dependencies: [
        .package(path: "../SakeDomain")
    ],
    targets: [
        .target(name: "SakeTestSupport", dependencies: ["SakeDomain"])
    ]
)
