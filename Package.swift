// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "HayabusaMobile",
    platforms: [.iOS(.v17), .macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/ml-explore/mlx-swift-lm.git", branch: "main"),
    ],
    targets: [
        .executableTarget(
            name: "HayabusaMobile",
            dependencies: [
                .product(name: "MLXLLM", package: "mlx-swift-lm"),
                .product(name: "MLXLMCommon", package: "mlx-swift-lm"),
            ],
            path: "Sources/HayabusaMobile"
        ),
    ]
)
