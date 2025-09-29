// swift-tools-version: 5.7
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "ThreeColumnLayout",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "ThreeColumnLayout",
            targets: ["ThreeColumnLayout"]),
    ],
    dependencies: [
        // No external dependencies - pure SwiftUI
    ],
    targets: [
        .target(
            name: "ThreeColumnLayout",
            dependencies: []),
        .testTarget(
            name: "ThreeColumnLayoutTests",
            dependencies: ["ThreeColumnLayout"]),
    ]
)