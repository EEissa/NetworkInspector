// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "NetworkInspector",
    platforms: [.macOS(.v13), .iOS(.v16)],
    products: [
        .library(name: "NetworkInspector", targets: ["NetworkInspector"]),
        .executable(name: "inspect", targets: ["Demo"])
    ],
    targets: [
        .target(name: "NetworkInspector"),
        .executableTarget(name: "Demo", dependencies: ["NetworkInspector"]),
        .testTarget(name: "NetworkInspectorTests", dependencies: ["NetworkInspector"])
    ]
)
