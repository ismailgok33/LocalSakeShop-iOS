// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "SakeDomain",
    platforms: [.iOS(.v26), .macOS(.v15)],
    products: [
        .library(name: "SakeDomain", targets: ["SakeDomain"])
    ],
    targets: [
        .target(name: "SakeDomain"),
        .testTarget(name: "SakeDomainTests", dependencies: ["SakeDomain"])
    ]
)
