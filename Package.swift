// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "toolbar-airpods",
    platforms: [.macOS(.v15)],
    targets: [
        .target(name: "ToolbarAirPodsKit"),
        .executableTarget(name: "ToolbarAirPods", dependencies: ["ToolbarAirPodsKit"]),
        .testTarget(name: "ToolbarAirPodsKitTests", dependencies: ["ToolbarAirPodsKit"]),
    ]
)
