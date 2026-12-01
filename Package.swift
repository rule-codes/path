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
        .library(
            name: "Path Test Support",
            targets: ["Path Test Support"]
        ),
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
    ],
    targets: [
        .testTarget(
            name: "Absorbed swift-path-tagged Tests",
            dependencies: [
                .target(name: "Path"),
                .product(name: "String", package: "string"),
                .product(name: "Tagged", package: "tagged"),
            ],
            path: "Tests/Absorbed swift-path-tagged"
        ),
        .testTarget(
            name: "Absorbed swift-path-error Tests",
            dependencies: [
                .target(name: "Path"),
                .product(name: "Error", package: "error"),
            ],
            path: "Tests/Absorbed swift-path-error"
        ),
        .target(
            name: "Path",
            dependencies: [
                .product(name: "String", package: "string"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Ownership", package: "ownership"),
                .product(name: "Error", package: "error"),
            ],
            swiftSettings: [
                .define(
                    "PATH_AVAILABLE",
                    .when(platforms: [
                        .macOS, .iOS, .tvOS, .watchOS, .visionOS,
                        .linux, .windows, .android, .openbsd,
                    ])
                )
            ]
        ),
        .target(
            name: "Path Foundation Integration",
            dependencies: [.target(name: "Path")]
        ),
        .testTarget(
            name: "Path Foundation Integration Tests",
            dependencies: [.target(name: "Path Foundation Integration")]
        ),
        .target(
            name: "Path Test Support",
            dependencies: [
                .target(name: "Path"),
                .product(
                    name: "Tagged Test Support",
                    package: "tagged"
                ),
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Path Tests",
            dependencies: [
                .product(name: "Binary", package: "binary"),
                .product(name: "Ownership", package: "ownership"),
                .target(name: "Path"),
                .target(name: "Path Test Support"),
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
