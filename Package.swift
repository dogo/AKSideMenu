// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "AKSideMenu",
    platforms: [.iOS(.v15)],
    products: [
        .library(
            name: "AKSideMenu",
            targets: ["AKSideMenu"]
        ),
    ],
    targets: [
        .target(name: "AKSideMenu"),
        .testTarget(
            name: "AKSideMenuTests",
            dependencies: ["AKSideMenu"]
        ),
    ]
)
