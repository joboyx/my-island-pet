// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MyIsland",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "MyIsland",
            path: "MyIsland",
            exclude: ["Info.plist"],
            resources: [
                .copy("Resources")
            ]
        )
    ]
)
