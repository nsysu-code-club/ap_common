// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "ap_common_plugin",
    platforms: [.iOS(.v14)],
    products: [
        .library(name: "ap-common-plugin", targets: ["ap_common_plugin"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "ap_common_plugin",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: [.process("PrivacyInfo.xcprivacy")]
        )
    ]
)
