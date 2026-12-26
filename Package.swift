// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "EkPause",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "EkPause", targets: ["EkPause"]),
        .library(name: "EkPauseCore", targets: ["EkPauseCore"]),
    ],
    targets: [
        .target(name: "EkPauseCore"),
        .executableTarget(name: "EkPause", dependencies: ["EkPauseCore"]),
        .testTarget(name: "EkPauseCoreTests", dependencies: ["EkPauseCore"]),
    ]
)
