// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SakeDomain",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "SakeDomain", targets: ["SakeDomain"])
    ],
    targets: [
        .target(name: "SakeDomain"),
        .testTarget(name: "SakeDomainTests", dependencies: ["SakeDomain"])
    ]
)
