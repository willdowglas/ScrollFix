// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ScrollFix",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "ScrollFix", targets: ["ScrollFix"]),
        .library(name: "ScrollFixCore", targets: ["ScrollFixCore"]),
    ],
    targets: [
        .executableTarget(
            name: "ScrollFix",
            dependencies: ["ScrollFixCore"]
        ),
        .target(name: "ScrollFixCore"),
        .testTarget(
            name: "ScrollFixCoreTests",
            dependencies: ["ScrollFixCore"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
