// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "FinanceStore",
    platforms: [.macOS(.v26)],
    products: [
        .library(name: "FinanceStore", targets: ["FinanceStore"]),
    ],
    dependencies: [
        .package(path: "../FinanceCore"),
        // The trait replaces macOS's plain SQLite with SQLCipher, which encrypts the file.
        .package(url: "https://github.com/jberkel/SQLite.swift.git", from: "0.18.0", traits: ["SQLCipher"]),
        // Only the tests use it directly, to simulate a database without encryption.
        .package(url: "https://github.com/sqlcipher/SQLCipher.swift", from: "4.22.0"),
    ],
    targets: [
        .target(
            name: "FinanceStore",
            dependencies: [
                "FinanceCore",
                .product(name: "SQLite", package: "SQLite.swift"),
            ]
        ),
        .testTarget(
            name: "FinanceStoreTests",
            dependencies: [
                "FinanceStore",
                .product(name: "SQLite", package: "SQLite.swift"),
                .product(name: "SQLCipher", package: "SQLCipher.swift"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)
