// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "ScrcpyIOS",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "ScrcpyIOS",
            targets: ["ScrcpyIOS"]
        ),
    ],
    dependencies: [
        // no external dependencies currently
    ],
    targets: [
        .target(
            name: "ScrcpyIOS",
            path: "Sources/ScrcpyIOS",
            resources: []
        ),
        .testTarget(
            name: "ScrcpyIOSTests",
            dependencies: ["ScrcpyIOS"]
        ),
    ]
)
