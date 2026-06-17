// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SakeTestSupport",
    platforms: [.iOS(.v26), .macOS(.v15)],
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
