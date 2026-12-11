// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "VentusOpenMeteo",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
        .tvOS(.v26),
        .visionOS(.v26),
        .watchOS(.v26)
    ],
    products: [
        .library(name: "VentusOpenMeteo", targets: ["VentusOpenMeteo"]),
    ],
    dependencies: [
        .package(url: "https://github.com/forescoop/ventus-core.git", branch: "dev"),
    ],
    targets: [
        .target(
            name: "VentusOpenMeteo",
            dependencies: [.product(name: "Ventus", package: "ventus-core")],
            path: "Sources/VentusOpenMeteo"),
        .testTarget(
            name: "VentusOpenMeteoTests",
            dependencies: ["VentusOpenMeteo", .product(name: "Ventus", package: "ventus-core")],
            path: "Tests/VentusOpenMeteoTests"),
    ]
)
