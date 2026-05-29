// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "SpatialEngine",
    platforms: [
        .macOS(.v14),
        .iOS(.v17)
    ],
    products: [
        .executable(
            name: "SpatialEngine",
            targets: ["SpatialApp"]
        )
    ],
    targets: [
        .executableTarget(
            name: "SpatialApp",
            path: "."
        )
    ]
)