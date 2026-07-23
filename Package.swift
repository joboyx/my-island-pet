// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MyIslandPet",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "MyIslandPet",
            path: "MyIslandPet",
            exclude: ["Info.plist"],
            resources: [
                .copy("Resources")
            ]
        )
    ]
)
