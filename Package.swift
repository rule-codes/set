// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "set",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Set", targets: ["Set"]),
        .library(name: "Set Ordered", targets: ["Set Ordered"]),
        .library(name: "Set Persistent", targets: ["Set Persistent"]),
        .library(name: "Set Algebra", targets: ["Set Algebra"]),
        .library(name: "Set Algebra Test Support", targets: ["Set Algebra Test Support"]),
    ],
    traits: [
        .trait(name: "Persistent", description: "Set Persistent: a set whose copies share what did not change"),
        .trait(name: "Algebra", description: "Set Algebra: union, intersection, difference and powerset of memberships"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/algebra", branch: "main"),
        .package(url: "https://github.com/rule-codes/builder", branch: "main"),
        .package(url: "https://github.com/rule-codes/initialization", branch: "main"),
        .package(url: "https://github.com/rule-codes/iterator", branch: "main"),
        .package(url: "https://github.com/rule-codes/store", branch: "main"),
        .package(url: "https://github.com/rule-codes/index", branch: "main"),
        .package(url: "https://github.com/rule-codes/hash-table", branch: "main"),
        .package(url: "https://github.com/rule-codes/hash-trie", branch: "main"),
        .package(url: "https://github.com/rule-codes/empty", branch: "main"),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main", traits: ["Linear", "Sharing"]),
        .package(url: "https://github.com/rule-codes/storage", branch: "main", traits: ["Memory"]),
        .package(url: "https://github.com/rule-codes/memory", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
    ],
    targets: [
        .target(
            name: "Set",
            dependencies: [
                .product(name: "Hash Table Indexed", package: "hash-table"),
                .product(name: "Hash Table", package: "hash-table"),
                .product(name: "Buffer Sharing", package: "buffer"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear", package: "buffer"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Index", package: "index"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Cardinal", package: "cardinal"),
            ]
        ),
        .target(
            name: "Set Ordered",
            dependencies: [
                .target(name: "Set"),
                .product(name: "Hash Table Indexed", package: "hash-table"),
                .product(name: "Hash Table", package: "hash-table"),
                .product(name: "Buffer Sharing", package: "buffer"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear", package: "buffer"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Index", package: "index"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Cardinal", package: "cardinal"),
            ]
        ),
        .target(
            name: "Set Persistent",
            dependencies: [
                .target(name: "Set"),
                .product(name: "Hash Trie", package: "hash-trie", condition: .when(traits: ["Persistent"])),
                .product(name: "Empty", package: "empty", condition: .when(traits: ["Persistent"])),
                .product(name: "Store", package: "store", condition: .when(traits: ["Persistent"])),
                .product(name: "Index", package: "index", condition: .when(traits: ["Persistent"])),
                .product(name: "Builder", package: "builder", condition: .when(traits: ["Algebra"])),
                .product(name: "Iterator", package: "iterator", condition: .when(traits: ["Algebra"])),
                .product(name: "Algebra", package: "algebra", condition: .when(traits: ["Algebra"])),
            ]
        ),
        .target(
            name: "Set Algebra",
            dependencies: [
                .target(name: "Set"),
                .product(name: "Builder", package: "builder", condition: .when(traits: ["Algebra"])),
                .product(name: "Iterator", package: "iterator", condition: .when(traits: ["Algebra"])),
                .product(name: "Algebra", package: "algebra", condition: .when(traits: ["Algebra"])),
                .product(name: "Initialization", package: "initialization", condition: .when(traits: ["Algebra"])),
            ]
        ),
        .target(
            name: "Set Algebra Test Support",
            dependencies: [
                .target(name: "Set Algebra")
            ],
            path: "Tests/Set Algebra Support"
        ),
        .testTarget(
            name: "Set Tests",
            dependencies: [
                .target(name: "Set"),
                .product(name: "Hash Table Test Support", package: "hash-table"),
                .product(name: "Buffer Test Support", package: "buffer"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Index", package: "index"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear", package: "buffer"),
                .product(name: "Buffer Sharing", package: "buffer"),
                .product(name: "Hash Table", package: "hash-table"),
                .product(name: "Hash Table Indexed", package: "hash-table"),
                .product(name: "Memory", package: "memory"),
            ]
        ),
        .testTarget(
            name: "Set Ordered Tests",
            dependencies: [
                .target(name: "Set Ordered"),
                .product(name: "Hash Table Test Support", package: "hash-table"),
                .product(name: "Buffer Test Support", package: "buffer"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear", package: "buffer"),
                .product(name: "Buffer Sharing", package: "buffer"),
                .product(name: "Hash Table", package: "hash-table"),
                .product(name: "Hash Table Indexed", package: "hash-table"),
                .product(name: "Index", package: "index"),
                .product(name: "Memory", package: "memory"),
                .target(name: "Set"),
                .product(name: "Storage", package: "storage"),
            ]
        ),
        .testTarget(
            name: "Set Persistent Tests",
            dependencies: [
                .target(name: "Set Persistent"),
                .target(name: "Set Algebra"),
                .product(name: "Buffer Test Support", package: "buffer"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ordinal", package: "ordinal"),
            ]
        ),
        .testTarget(
            name: "Set Algebra Tests",
            dependencies: [
                .target(name: "Set Algebra"),
                .target(name: "Set Algebra Test Support"),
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
