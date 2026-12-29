// swift-tools-version: 5.9
// Nur zum Testen der Kernlogik (`swift test`). Die App selbst baut build.sh mit swiftc.
import PackageDescription

let package = Package(
    name: "StayFocused",
    platforms: [.macOS(.v13)],
    targets: [
        .target(name: "Core", path: "Sources/Core"),
        .testTarget(name: "CoreTests", dependencies: ["Core"], path: "Tests/CoreTests"),
    ]
)
