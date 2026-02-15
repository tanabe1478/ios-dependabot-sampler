// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "IOSDependabotSampler",
    platforms: [
        .iOS(.v15),
    ],
    products: [
        .library(
            name: "IOSDependabotSampler",
            targets: ["IOSDependabotSampler"]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/Alamofire/Alamofire.git",
            .upToNextMinor(from: "5.11.1")
        ),
        .package(
            url: "https://github.com/onevcat/Kingfisher.git",
            .upToNextMinor(from: "8.5.0")
        ),
    ],
    targets: [
        .target(
            name: "IOSDependabotSampler",
            dependencies: [
                "Alamofire",
                "Kingfisher",
            ]
        ),
    ]
)
