// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "path",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Path",
            targets: ["Path"]
        ),
        .library(
            name: "Path Foundation Integration",
            targets: ["Path Foundation Integration"]
        ),
        .library(name: "Path Test Support", targets: ["Path Test Support"]),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/string",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/binary",
            branch: "main",
            traits: ["Serializer"]
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ownership",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/error",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ordinal",
            branch: "main"
        ),
    ],
    targets: [
        .target(
            name: "Path",
            dependencies: [
                .product(name: "String", package: "string"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Error", package: "error"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Ordinal", package: "ordinal"),
            ],
            swiftSettings: [
                .define(
                    "PATH_AVAILABLE",
                    .when(platforms: [
                        .macOS, .iOS, .tvOS, .watchOS, .visionOS,
                        .linux, .windows, .android, .openbsd, .wasi,
                    ])
                )
            ]
        ),
        .target(
            name: "Path Foundation Integration",
            dependencies: [.target(name: "Path")]
        ),
        .target(
            name: "Path Test Support",
            dependencies: [
                .target(name: "Path"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "String Test Support", package: "string"),
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Path Foundation Integration Tests",
            dependencies: [.target(name: "Path Foundation Integration")]
        ),
        .testTarget(
            name: "Path Tests",
            dependencies: [
                .target(name: "Path Test Support"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Binary Standard Library Integration", package: "binary"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "String", package: "string"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Error", package: "error"),
                .target(name: "Path"),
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
