// swift-tools-version: 5.7
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "ThreeColumnLayoutExample",
    platforms: [
        .macOS(.v13)
    ],
    dependencies: [
        .package(path: "../")
    ],
    targets: [
        .executableTarget(
            name: "ThreeColumnLayoutExample",
            dependencies: [
                .product(name: "ThreeColumnLayout", package: "ThreeColumnLayoutFramework")
            ]
        )
    ]
)