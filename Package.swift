// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ScrollFix",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "ScrollFixCore", targets: ["ScrollFixCore"]),
    ],
    targets: [
        .target(name: "ScrollFixCore"),
        .testTarget(
            name: "ScrollFixCoreTests",
            dependencies: ["ScrollFixCore"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
