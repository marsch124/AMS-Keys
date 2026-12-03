// swift-tools-version:5.9
import PackageDescription

// AMS-Keys: the "All keys" window every AMS app shares. An app hands it its keys (grouped), and what the
// buttons do; the window, the key boxes beside their words, Open Settings, Help and Done come from here.
// 🚨 Nothing real ever goes in this repository.
let package = Package(
    name: "AMSKeys",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [.library(name: "AMSKeys", targets: ["AMSKeys"])],
    targets: [
        .target(name: "AMSKeys"),
        .testTarget(name: "AMSKeysTests", dependencies: ["AMSKeys"]),
    ]
)
