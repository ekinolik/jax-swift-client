// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "JaxSwiftClient",
    platforms: [
        .macOS(.v10_15),
        .iOS(.v13),
        .watchOS(.v6),
        .tvOS(.v13)
    ],
    products: [
        .library(
            name: "JaxSwiftClient",
            targets: ["JaxSwiftClient"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "JaxSwiftClient",
            dependencies: [],
            path: "Sources"
        ),
        .testTarget(
            name: "JaxSwiftClientTests",
            dependencies: ["JaxSwiftClient"]
        ),
    ]
)
