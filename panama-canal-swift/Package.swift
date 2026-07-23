// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
  name: "PanamaCanal",
  targets: [
    .target(name: "DataStructures"),
    .testTarget(
      name: "DataStructuresTests",
      dependencies: ["DataStructures"]
    ),
    .target(
      name: "PanamaCanalCore",
      dependencies: ["DataStructures"]),
    .testTarget(
      name: "PanamaCanalCoreTests",
      dependencies: ["PanamaCanalCore"]),
    .executableTarget(
      name: "PanamaCanal",
      dependencies: ["PanamaCanalCore"]
    ),
    .testTarget(
      name: "PanamaCanalTests",
      dependencies: ["PanamaCanal"]
    ),
  ],
  swiftLanguageModes: [.v6]
)
