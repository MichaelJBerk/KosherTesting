// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "kosher-swift-adapter",
    platforms: [.macOS(.v12)],
    dependencies: [
        .package(url: "https://github.com/MichaelJBerk/DaniSmithKosherSwift", branch: "ds-master-accuracy")
        // .package(path: "/Users/michaelberk/Documents/DaniSmithKosherSwift")
    ],
    targets: [
        .executableTarget(
            name: "kosher-swift-adapter",
            dependencies: [
                .product(name: "KosherSwift", package: "DaniSmithKosherSwift")
            ]
        ),
    ]
)
