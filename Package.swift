// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "fido-convenience-metadata-service",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "FIDO Convenience Metadata Service", targets: ["FIDO Convenience Metadata Service"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/fido-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9562", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5646", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8259", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-639", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-3166-1", branch: "main"),
    ],
    targets: [
        .target(
            name: "FIDO Convenience Metadata Service",
            dependencies: [
                .product(name: "Byte", package: "byte"),
                .product(name: "FIDO", package: "fido-publications"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "IETF RFC 9562", package: "ietf-rfc-9562"),
                .product(name: "IETF RFC 5646", package: "ietf-rfc-5646"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
                .product(name: "ISO 639", package: "iso-639"),
                .product(name: "ISO 3166-1", package: "iso-3166-1"),
            ]
        ),
        .testTarget(
            name: "FIDO Convenience Metadata Service Tests",
            dependencies: [
                .target(name: "FIDO Convenience Metadata Service")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
