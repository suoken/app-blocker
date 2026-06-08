// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AppBlocker",
    platforms: [
        .macOS(.v13)
    ],
    targets: [
        .executableTarget(
            name: "AppBlocker",
            path: "Sources/AppBlocker"
        )
    ]
)
