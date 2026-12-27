// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "SelkieSliders",
    platforms: [.macOS(.v14), .iOS(.v17), .macCatalyst(.v17), .visionOS(.v1)],
    products: [.library(name: "SelkieSliders", targets: ["SelkieSliders"])],
    targets: [
        .target(name: "SelkieSliders"),
        .testTarget(name: "SelkieSlidersTests", dependencies: ["SelkieSliders"]),
    ]
)
