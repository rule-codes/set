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
        .library(name: "Set Algebra", targets: ["Set Algebra"]),
        .library(name: "Set Algebra Test Support", targets: ["Set Algebra Test Support"]),

        .library(
            name: "Set Primitive",
            targets: ["Set Primitive"]
        ),

        .library(
            name: "Set Protocol",
            targets: ["Set Protocol"]
        ),

        .library(
            name: "Set",
            targets: ["Set"]
        ),

        .library(
            name: "Set Test Support",
            targets: ["Set Test Support"]
        ),
        .library(
            name: "Set Ordered Primitive",
            targets: ["Set Ordered Primitive"]
        ),
        .library(
            name: "Set Ordered",
            targets: ["Set Ordered"]
        ),
    ],
    traits: [
        .trait(name: "Algebra", description: "Set Algebra: union, intersection, difference and powerset of memberships")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/algebra", branch: "main"),
        .package(url: "https://github.com/rule-codes/builder", branch: "main"),
        .package(url: "https://github.com/rule-codes/iterator", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/store",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/hash-table",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ownership-shared",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/buffer-linear",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Memory"]
        ),
        .package(
            url: "https://github.com/rule-codes/memory",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/memory-allocation",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ordinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
    ],
    targets: [

        .target(
            name: "Set Primitive",
            dependencies: [
                .product(name: "Memory Allocator Protocol", package: "memory-allocation"),
                .product(name: "Hash Indexed Primitive", package: "hash-table"),
                .product(name: "Hash Table Primitive", package: "hash-table"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(name: "Buffer", package: "buffer"),
                .product(
                    name: "Buffer Linear Primitive",
                    package: "buffer-linear"
                ),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Index", package: "index"),
            ]
        ),

        .target(
            name: "Set Protocol",
            dependencies: [
                .target(name: "Set Primitive"),
                .product(name: "Store", package: "store"),
                .product(name: "Index", package: "index"),
            ]
        ),

        .target(
            name: "Set",
            dependencies: [
                .product(name: "Memory Allocator Protocol", package: "memory-allocation"),
                .product(name: "Buffer Linear", package: "buffer-linear"),
                .target(name: "Set Primitive"),
                .target(name: "Set Protocol"),
                .product(name: "Hash Indexed Primitive", package: "hash-table"),
                .product(name: "Hash Table Primitive", package: "hash-table"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(name: "Buffer", package: "buffer"),
                .product(
                    name: "Buffer Linear Primitive",
                    package: "buffer-linear"
                ),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Index", package: "index"),
            ]
        ),

        .target(
            name: "Set Test Support",
            dependencies: [
                .target(name: "Set"),
                .product(name: "Index Test Support", package: "index"),
            ],
            path: "Tests/Support"
        ),

        .testTarget(
            name: "Set Tests",
            dependencies: [
                .target(name: "Set"),
                .target(name: "Set Test Support"),
                .product(
                    name: "Hash Table Test Support",
                    package: "hash-table"
                ),
                .product(
                    name: "Buffer Test Support",
                    package: "buffer"
                ),
                .product(
                    name: "Tagged",
                    package: "tagged"
                ),
                .product(
                    name: "Ordinal",
                    package: "ordinal"
                ),
            ]
        ),

        .testTarget(
            name: "Decision Set Integration Tests",
            dependencies: [
                .target(name: "Set"), .product(name: "Cardinal", package: "cardinal"), .product(name: "Ordinal", package: "ordinal"), .product(name: "Tagged", package: "tagged"),
                .product(name: "Index", package: "index"), .product(name: "Storage", package: "storage"), .product(name: "Store", package: "store"),
                .product(name: "Buffer", package: "buffer"),
            ],
            path: "Tests/Decision Set Integration Tests"
        ),
        .target(
            name: "Set Ordered Primitive",
            dependencies: [
                .product(name: "Memory Allocator Protocol", package: "memory-allocation"),
                .target(name: "Set Primitive"),
                .product(name: "Hash Indexed Primitive", package: "hash-table"),
                .product(name: "Hash Table Primitive", package: "hash-table"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(name: "Buffer", package: "buffer"),
                .product(
                    name: "Buffer Linear Primitive",
                    package: "buffer-linear"
                ),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Index", package: "index"),
            ],
            path: "Sources/Set Ordered Primitive"
        ),
        .target(
            name: "Set Ordered",
            dependencies: [
                .product(name: "Memory Allocator Protocol", package: "memory-allocation"),
                .target(name: "Set Ordered Primitive"),
                .product(name: "Hash Indexed Primitive", package: "hash-table"),
                .product(name: "Hash Table Primitive", package: "hash-table"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(name: "Buffer", package: "buffer"),
                .product(
                    name: "Buffer Linear Primitive",
                    package: "buffer-linear"
                ),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocator",
                    package: "memory-allocation"
                ),
                .product(name: "Index", package: "index"),
                .product(
                    name: "Ordinal",
                    package: "ordinal"
                ),
            ],
            path: "Sources/Set Ordered"
        ),
        .testTarget(
            name: "Set Ordered Tests",
            dependencies: [
                .target(name: "Set Ordered"),
                .product(
                    name: "Hash Table Test Support",
                    package: "hash-table"
                ),
                .product(
                    name: "Buffer Test Support",
                    package: "buffer"
                ),
                .product(
                    name: "Tagged",
                    package: "tagged"
                ),
                .product(
                    name: "Ordinal",
                    package: "ordinal"
                ),
            ],
            path: "Tests/Set Ordered Tests"
        ),
        .target(
            name: "Set Algebra",
            dependencies: [
                .target(name: "Set"),
                .product(name: "Builder", package: "builder", condition: .when(traits: ["Algebra"])),
                .product(name: "Iterator", package: "iterator", condition: .when(traits: ["Algebra"])),
                .product(name: "Algebra", package: "algebra", condition: .when(traits: ["Algebra"])),
            ]
        ),
        .target(
            name: "Set Algebra Test Support",
            dependencies: [
                .target(name: "Set Algebra"),
                .target(name: "Set Test Support"),
                .product(name: "Iterator", package: "iterator", condition: .when(traits: ["Algebra"])),
            ],
            path: "Tests/Set Algebra Support"
        ),
        .testTarget(
            name: "Set Algebra Tests",
            dependencies: [
                .target(name: "Set Algebra"),
                .target(name: "Set Algebra Test Support"),
            ],
            path: "Tests/Set Algebra Tests"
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
