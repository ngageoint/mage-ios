// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Attachment",
    platforms: [.iOS(.v26)],
    products: [
        .library(
            name: "Attachment",
            targets: ["Attachment"]
        )
    ],
    dependencies: [
        .package(path: "../ServerDTO"),
        .package(path: "../Persistence"),
        .package(path: "../CodableExtensions"),
        .package(path: "../SendableExtensions"),
        .package(path: "../APIRouter"),
        .package(
            url: "https://github.com/apple/swift-async-algorithms",
            from: "1.1.1"
        )
    ],
    targets: [
        .target(
            name: "Attachment",
            dependencies: [
                "ServerDTO",
                "Persistence",
                "APIRouter",
                "SendableExtensions",
                "CodableExtensions",
                .product(
                    name: "AsyncAlgorithms",
                    package: "swift-async-algorithms"
                )
            ],
            swiftSettings: [
                .treatAllWarnings(as: .error)
            ]
        ),
        .testTarget(
            name: "AttachmentTests",
            dependencies: [
                "Attachment"
            ],
            swiftSettings: [
                .treatAllWarnings(as: .error)
            ]
        )
    ]
)
