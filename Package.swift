// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "SystemCleaner",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .executable(name: "SystemCleaner", targets: ["SystemCleaner"])
    ],
    targets: [
        .executableTarget(
            name: "SystemCleaner",
            dependencies: ["SystemCleanerLib"],
            path: "SystemCleaner"
        ),
        .target(
            name: "SystemCleanerLib",
            dependencies: [],
            path: "Shared"
        ),
        .target(
            name: "PrivilegedHelper",
            dependencies: ["SystemCleanerLib"],
            path: "PrivilegedHelper"
        )
    ]
)