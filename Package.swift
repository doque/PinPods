// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "PinPods",
    platforms: [.macOS(.v15)],
    targets: [
        .target(name: "PinPodsKit"),
        .executableTarget(name: "PinPods", dependencies: ["PinPodsKit"]),
        .testTarget(name: "PinPodsKitTests", dependencies: ["PinPodsKit"]),
    ]
)
