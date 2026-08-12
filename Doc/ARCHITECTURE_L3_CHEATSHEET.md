# Architecture Level 3 Cheatsheet — Multi-Module SPM + AsyncStream + WebSocket

Ringkasan 1 halaman. Detail: lihat [ARCHITECTURE_L3_README.md](./ARCHITECTURE_L3_README.md).

## SPM Package Structure

```
Packages/CoreNetwork/
├── Package.swift              // manifest
├── Sources/CoreNetwork/       // source (public = exported)
└── Tests/CoreNetworkTests/    // tests per-package
```

## Package.swift (Manifest)

```swift
let package = Package(
    name: "CoreNetwork",
    platforms: [.iOS(.v17)],
    products: [.library(name: "CoreNetwork", targets: ["CoreNetwork"])],
    targets: [
        .target(name: "CoreNetwork"),
        .testTarget(name: "CoreNetworkTests", dependencies: ["CoreNetwork"])
    ]
)
```

## AsyncStream (Real-time Data)

```swift
// PRODUCER — emit values seiring waktu
var prices: AsyncStream<Price> {
    AsyncStream { continuation in
        let task = Task {
            while !Task.isCancelled {
                continuation.yield(generatePrice())
                try? await Task.sleep(for: .seconds(1))
            }
        }
        continuation.onTermination = { _ in task.cancel() }
    }
}

// CONSUMER — subscribe di View
.task {
    for await price in simulator.prices {
        latestPrice = price   // update UI setiap value baru
    }
}
```

## WebSocket

```swift
let client = WebSocketClient(url: wsURL)

// Receive
for await message in client.messages { handle(message) }

// Send
client.send(message: "subscribe:AAPL")

// Disconnect
client.disconnect()
```

## APIClient (Configurable)

```swift
let client = APIClient(config: APIClientConfig(
    baseURL: "https://api.example.com",
    timeout: 30,
    defaultHeaders: ["X-API-Key": "abc"]
))

let posts: [Post] = try await client.get(path: "/posts")
let result: Post = try await client.post(path: "/posts", body: newPost)
```

## Mapping RN → Swift

| React Native | Swift |
|---|---|
| `socket.on('event', handler)` | `for await value in stream { }` |
| `observable$.subscribe()` | `for await value in stream { }` |
| `sub.unsubscribe()` | `.task` auto-cancel |
| `setInterval + emit` | `Task { while !cancelled { yield; sleep } }` |
| Monorepo (Nx/Lerna) | SPM local packages |
| `package.json` | `Package.swift` |
| `export` | `public` |
| Private (not exported) | `internal` (default) |

## Access Control

| Swift | TS | Scope |
|---|---|---|
| `public` | `export` | Visible ke consumer |
| `internal` | (not exported) | Dalam package saja |
| `private` | `private` | Dalam file saja |

## Feature Module Pattern

```
Packages/
├── CoreNetwork/      → HTTP, WebSocket (no deps)
├── CoreUI/           → Shared components (no deps)
├── CoreAuth/         → Token, Keychain (→ CoreNetwork)
├── FeatureHome/      → (→ CoreNetwork, CoreUI)
└── FeatureTrading/   → (→ CoreNetwork, CoreUI, CoreAuth)

App/ → import all, compose together (thin shell)
```

## Aturan

1. Package punya test sendiri — tidak butuh main app
2. `public` hanya yang perlu — sisanya `internal`
3. AsyncStream auto-cancel via `.task`
4. Feature TIDAK depend Feature — via protocol/coordinator
5. `while !Task.isCancelled` — loop cek cancellation
6. `continuation.onTermination` — selalu cleanup
7. Core packages = standalone (no feature deps)
8. App = thin shell (import + compose)
9. **JANGAN Add Files folder Packages ke main target** — error `PackageDescription` / `CoreNetwork` not found. Add via Project → Package Dependencies → Add Local
10. **Test files HANYA di test target** — bukan main app target
