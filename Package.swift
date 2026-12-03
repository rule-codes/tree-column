// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "tree-column",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Tree Column",
            targets: ["Tree Column"]
        )
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/tree",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/store",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/storage", branch: "main", traits: ["Generational", "Memory"]),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main", traits: ["Linear", "Ring", "Shared"]),
        .package(url: "https://github.com/rule-codes/memory", branch: "main"),
    ],
    targets: [
        .target(
            name: "Tree Column",
            dependencies: [
                .product(name: "Tree", package: "tree"),
                .product(name: "Index", package: "index"),
                .product(name: "Store", package: "store"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear", package: "buffer"),
                .product(name: "Buffer Ring", package: "buffer"),
                .product(name: "Memory Allocator Pool", package: "memory"),
                .product(name: "Memory Pool", package: "memory"),
                .product(name: "Memory Allocator", package: "memory"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Buffer Shared", package: "buffer"),
            ]
        ),
        .testTarget(
            name: "Tree Column Tests",
            dependencies: [
                .product(name: "Tree", package: "tree"),
                .target(name: "Tree Column"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
