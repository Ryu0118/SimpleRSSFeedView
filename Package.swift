// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "SimpleRSSFeedView",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
        .visionOS(.v1),
    ],
    products: [
        .library(
            name: "SimpleRSSFeedView",
            targets: ["SimpleRSSFeedView"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/Ryu0118/RSSKit.git", from: "0.2.0"),
        .package(url: "https://github.com/Ryu0118/OGPToolBox.git", from: "0.1.0"),
    ],
    targets: [
        .target(
            name: "SimpleRSSFeedView",
            dependencies: [
                .product(name: "RSSKit", package: "RSSKit"),
                .product(name: "OGPImageView", package: "OGPToolBox"),
            ]
        ),
    ]
)
