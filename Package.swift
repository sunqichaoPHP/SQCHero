// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "SQCHero",
    platforms: [
        .iOS(.v15),
        .macOS(.v12)
    ],
    products: [
        .library(name: "SQCHero", targets: ["SQCHero"]),
    ],
    targets: [
        .target(name: "SQCHero", path: "Sources/SQCHero"),
    ]
)
