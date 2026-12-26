// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "FinanceCore",
    platforms: [.macOS(.v26)],
    products: [
        .library(name: "FinanceCore", targets: ["FinanceCore"]),
    ],
    targets: [
        .target(name: "FinanceCore"),
        .testTarget(name: "FinanceCoreTests", dependencies: ["FinanceCore"]),
    ],
    swiftLanguageModes: [.v6]
)
