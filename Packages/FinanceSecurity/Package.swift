// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "FinanceSecurity",
    platforms: [.macOS(.v26)],
    products: [
        .library(name: "FinanceSecurity", targets: ["FinanceSecurity"]),
    ],
    targets: [
        .target(name: "FinanceSecurity"),
        .testTarget(name: "FinanceSecurityTests", dependencies: ["FinanceSecurity"]),
    ],
    swiftLanguageModes: [.v6]
)
