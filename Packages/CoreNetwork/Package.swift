// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

// ============================================================================
// CoreNetwork = Swift Package Manager (SPM) local package.
//
// ~ Analog TypeScript/Monorepo:
//   - Nx library: libs/core-network/
//   - Lerna package: packages/core-network/
//   - package.json: { "name": "@app/core-network", "main": "src/index.ts" }
//
// KENAPA PACKAGE TERPISAH?
//
// 1. BUILD TIME: hanya rebuild package yang berubah (incremental)
// 2. TEAM: tim berbeda bisa kerja paralel tanpa conflict
// 3. REUSE: package bisa dipakai di app lain (share antar project)
// 4. TEST ISOLATION: test per-package, tidak perlu build seluruh app
// 5. CLEAR BOUNDARY: public API jelas (hanya yang di-export)
//
// STRUKTUR:
//   Packages/CoreNetwork/
//   ├── Package.swift          ← manifest (seperti package.json)
//   ├── Sources/CoreNetwork/   ← source code
//   └── Tests/CoreNetworkTests/ ← unit tests
//
// CARA PAKAI di main app:
//   1. Xcode → Project → Package Dependencies → Add Local
//   2. Pilih folder Packages/CoreNetwork
//   3. import CoreNetwork di file yang butuh
// ============================================================================
let package = Package(
    name: "CoreNetwork",
    platforms: [
        .iOS(.v17)    // minimum iOS 17 (sesuai main app target)
    ],
    products: [
        // Library = apa yang di-export ke consumer (main app).
        // ~ Analog: "exports" di package.json
        .library(
            name: "CoreNetwork",
            targets: ["CoreNetwork"]
        ),
    ],
    targets: [
        // Source target — kode utama.
        .target(
            name: "CoreNetwork",
            path: "Sources/CoreNetwork"
        ),
        // Test target — unit tests.
        .testTarget(
            name: "CoreNetworkTests",
            dependencies: ["CoreNetwork"],
            path: "Tests/CoreNetworkTests"
        ),
    ]
)
