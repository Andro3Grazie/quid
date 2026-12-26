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
    ],
    targets: [
        .target(name: "FinanceStore", dependencies: ["FinanceCore"]),
        .testTarget(name: "FinanceStoreTests", dependencies: ["FinanceStore"]),
    ],
    swiftLanguageModes: [.v6]
)
