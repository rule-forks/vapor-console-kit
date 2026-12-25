// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "vapor-console-kit",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "ConsoleKit", targets: ["ConsoleKit"]),
        .library(name: "ConsoleKitTerminal", targets: ["ConsoleKitTerminal"]),
        .library(name: "ConsoleKitCommands", targets: ["ConsoleKitCommands"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/console", branch: "main"),
        .package(url: "https://github.com/rule-codes/ecma-48", branch: "main"),
        .package(url: "https://github.com/rule-codes/kernel", branch: "main", traits: ["Terminal"]),
        .package(url: "https://github.com/rule-codes/lock", branch: "main"),
        .package(url: "https://github.com/rule-codes/terminal", branch: "main"),
        .package(url: "https://github.com/rule-forks/apple-swift-log", branch: "main"),
        .package(url: "https://github.com/rule-forks/apple-swift-nio", branch: "main"),
    ],
    targets: [
        .target(
            name: "ConsoleKit",
            dependencies: [
                .target(name: "ConsoleKitCommands"),
                .target(name: "ConsoleKitTerminal"),
            ]
        ),
        .target(
            name: "ConsoleKitCommands",
            dependencies: [
                .target(name: "ConsoleKitTerminal"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Lock", package: "lock"),
            ]
        ),
        .target(
            name: "ConsoleKitTerminal",
            dependencies: [
                .product(name: "Console", package: "console"),
                .product(name: "ECMA 48", package: "ecma-48"),
                .product(name: "Kernel Terminal", package: "kernel"),
                .product(name: "Lock", package: "lock"),
                .product(name: "Logging", package: "apple-swift-log"),
                .product(name: "Terminal", package: "terminal"),
            ]
        ),
        .testTarget(
            name: "ConsoleKitTests",
            dependencies: [
                .target(name: "ConsoleKit"),
                .target(name: "ConsoleKitCommands"),
                .target(name: "ConsoleKitTerminal"),
                .product(name: "Logging", package: "apple-swift-log"),
                .product(name: "NIOConcurrencyHelpers", package: "apple-swift-nio"),
            ]
        ),
        .testTarget(
            name: "AsyncConsoleKitTests",
            dependencies: [
                .target(name: "ConsoleKit"),
                .product(name: "NIOConcurrencyHelpers", package: "apple-swift-nio"),
            ]
        ),
        .testTarget(
            name: "ConsoleKitPerformanceTests",
            dependencies: [
                .target(name: "ConsoleKit"),
                .product(name: "Logging", package: "apple-swift-log"),
                .product(name: "NIOConcurrencyHelpers", package: "apple-swift-nio"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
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

for target in package.targets where target.type == .test {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableUpcomingFeature("ImmutableWeakCaptures"),
        ]
}
