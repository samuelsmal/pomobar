// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Pomobar",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "PomobarCore"),
        .executableTarget(name: "Pomobar", dependencies: ["PomobarCore"]),
        .testTarget(name: "PomobarCoreTests", dependencies: ["PomobarCore"]),
    ]
)
