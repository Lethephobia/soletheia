// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "infrastructure",
    platforms: [.iOS("15.0"), .macOS("12.0")],
    products: [.library(name: "infrastructure", targets: ["infrastructure"])],
    dependencies: [.package(name: "FlutterFramework", path: "../FlutterFramework")],
    targets: [
        .target(name: "infrastructure", dependencies: [
            .product(name: "FlutterFramework", package: "FlutterFramework")
        ])
    ]
)
