// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "indexed",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Indexed", targets: ["Indexed"]),

        .library(name: "Indexed Foundation Integration", targets: ["Indexed Foundation Integration"]),
        .library(name: "Indexed Test Support", targets: ["Indexed Test Support"]),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/property",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ordinal",
            branch: "main"
        ),
    ],
    targets: [
        .target(
            name: "Indexed",
            dependencies: [
                .product(name: "Index", package: "index"),
                .product(name: "Property", package: "property"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Ordinal", package: "ordinal"),
            ],
            path: "Sources/Indexed"
        ),

        .target(
            name: "Indexed Foundation Integration",
            dependencies: [
                .target(name: "Indexed")
            ],
            path: "Sources/Indexed Foundation Integration"
        ),
        .target(
            name: "Indexed Test Support",
            dependencies: [
                .target(name: "Indexed"),
                .product(name: "Index Test Support", package: "index"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Indexed Tests",
            dependencies: [
                .target(name: "Indexed"),
                .target(name: "Indexed Test Support"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Ordinal", package: "ordinal"),
            ],
            path: "Tests/Indexed Tests",
            resources: [.copy("Fixtures")]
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
