// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LocationManager",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "LocationManager", targets: ["LocationManager"])
    ],
    targets: [
        .target(name: "LocationManager")
    ]
)
