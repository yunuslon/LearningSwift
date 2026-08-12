# Architecture Level 3 — Multi-Module SPM + AsyncStream + WebSocket

Dokumentasi arsitektur Level 3: enterprise-scale untuk app besar (MIFX, Gojek, Tokopedia).

## Prasyarat

- Sudah selesai Level 1 (Protocol + DI + Test) dan Level 2 (Coordinator + Container + Token Refresh)
- Sudah paham RxJS / socket.io / EventEmitter di React Native

## Apa yang Ditambahkan (Level 2 → Level 3)

| Level 2 | Level 3 (baru) |
|---|---|
| Semua kode di 1 target | Multi-module SPM packages |
| URLSession (request-response) | + WebSocket (real-time bidirectional) |
| async/await (1 value) | + AsyncStream (multiple values seiring waktu) |
| Monolit app | Feature packages (modular) |

---

## 1. Swift Package Manager (SPM) — Multi-Module

### Analog TypeScript / Monorepo

| TypeScript (Nx/Lerna) | Swift (SPM) |
|---|---|
| `packages/core-network/` | `Packages/CoreNetwork/` |
| `package.json` | `Package.swift` |
| `"main": "src/index.ts"` | `.library(name: "CoreNetwork")` |
| `import { api } from '@app/core-network'` | `import CoreNetwork` |
| `"exports"` | `public` access modifier |
| `npm test --scope=core-network` | Test per-target di Package.swift |
| Nx affected (incremental build) | Xcode incremental per-package |

### Struktur Package

```
Packages/CoreNetwork/
├── Package.swift                          // manifest (targets, dependencies)
├── Sources/CoreNetwork/
│   ├── APIClient.swift                    // Configurable HTTP client
│   ├── WebSocketClient.swift              // Real-time bidirectional
│   └── PriceStreamSimulator.swift         // AsyncStream demo (mock server)
└── Tests/CoreNetworkTests/
    └── CoreNetworkTests.swift             // Unit tests per-package
```

### Package.swift — Manifest

```swift
let package = Package(
    name: "CoreNetwork",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "CoreNetwork", targets: ["CoreNetwork"])
    ],
    targets: [
        .target(name: "CoreNetwork", path: "Sources/CoreNetwork"),
        .testTarget(name: "CoreNetworkTests", dependencies: ["CoreNetwork"])
    ]
)
```

### Cara Add ke Main App (Xcode)

1. Project Settings → Package Dependencies → "+" → Add Local
2. Pilih folder `Packages/CoreNetwork`
3. Di file yang butuh: `import CoreNetwork`
4. Akses: hanya yang `public` yang visible

**PENTING — JANGAN Add Files folder Packages ke main target!**
- SPM package = project TERPISAH dengan Package.swift sendiri
- Kalau file di `Packages/` dimasukkan ke target `NavigationLab` → error:
  - `Unable to resolve module dependency: 'PackageDescription'`
  - `Unable to resolve module dependency: 'CoreNetwork'`
- Cara benar: Add Local Package via Project → Package Dependencies
- Kalau sudah terlanjur: klik kanan folder `Packages` → Delete → **Remove Reference** (bukan Move to Trash!)

### Access Control di Package

| Modifier | Visible di | Analog TS |
|---|---|---|
| `public` | Semua consumer (main app) | `export` |
| `internal` (default) | Hanya dalam package | Tidak di-export |
| `private` | Hanya dalam file | `private` |

```swift
// DI-EXPORT ke consumer:
public final class APIClient { ... }
public struct PriceUpdate { ... }

// TIDAK di-export (internal helper):
internal func parseResponse(...) { ... }
private var cache: [...] = []
```

---

## 2. AsyncStream — Real-time Data Pattern

### Analog React Native

| React Native | Swift |
|---|---|
| `socket.on('event', handler)` | `for await value in stream { }` |
| `observable$.subscribe(handler)` | `for await value in stream { }` |
| `new EventSource(url).onmessage` | `for await value in stream { }` |
| `subscription.unsubscribe()` | Task cancel (otomatis via `.task`) |
| `setInterval(() => emit(), 1000)` | `Task { while !Task.isCancelled { yield(); sleep() } }` |

### Konsep

AsyncStream = sequence of values that arrive over time.

```
Regular function:     request → [wait] → 1 response
AsyncStream:          subscribe → value → value → value → ... → complete/cancel
```

```swift
// PRODUCER: emit values seiring waktu
var prices: AsyncStream<PriceUpdate> {
    AsyncStream { continuation in
        // Setup connection / timer
        continuation.yield(price1)    // emit value 1
        continuation.yield(price2)    // emit value 2
        // ...
        continuation.finish()         // stream selesai (optional)

        continuation.onTermination = { _ in
            // Cleanup saat consumer berhenti listen
        }
    }
}

// CONSUMER: subscribe dan react ke setiap value
.task {
    for await price in simulator.prices {
        updateUI(price)   // dipanggil SETIAP ada value baru
    }
    // Keluar loop = stream selesai ATAU task di-cancel
}
```

### Lifecycle (auto-cancel)

```
View muncul → .task mulai → for await ... (listening)
                                ↓
                        value1 → update UI
                        value2 → update UI
                        value3 → update UI
                                ↓
View hilang → .task cancel → stream stop (onTermination) → cleanup
```

**Ini PERSIS seperti useEffect cleanup di React:**
```typescript
useEffect(() => {
    const sub = stream.subscribe(handler)
    return () => sub.unsubscribe()   // cleanup on unmount
}, [])
```

Di SwiftUI, `.task { for await ... }` handle KEDUANYA (subscribe + cleanup) otomatis.

---

## 3. WebSocket — Bidirectional Communication

### Analog React Native

| React Native (socket.io) | Swift (URLSessionWebSocketTask) |
|---|---|
| `io('wss://server.com')` | `WebSocketClient(url: wsURL)` |
| `socket.on('message', handler)` | `for await msg in client.messages { }` |
| `socket.emit('event', data)` | `client.send(message: data)` |
| `socket.disconnect()` | `client.disconnect()` |
| `socket.on('connect')` | `client.state == .connected` |
| `socket.on('disconnect')` | `client.state == .disconnected` |

### API

```swift
let client = WebSocketClient(url: URL(string: "wss://echo.websocket.org")!)

// Receive (AsyncStream)
for await message in client.messages {
    print("Received: \(message)")
}

// Send
client.send(message: "Hello server!")

// Disconnect
client.disconnect()
```

### Real App Use Case (MIFX)

```swift
// Trading app — real-time harga
let marketFeed = WebSocketClient(url: URL(string: "wss://market.mifx.com/prices")!)

.task {
    // Subscribe ke market data
    marketFeed.send(message: "{\"subscribe\": [\"XAUUSD\", \"EURUSD\"]}")

    // Consume real-time prices
    for await message in marketFeed.messages {
        let price = try JSONDecoder().decode(MarketPrice.self, from: Data(message.utf8))
        updateChart(price)
    }
}
```

---

## 4. Feature Module Structure (Production)

### Ideal Structure untuk App Besar

```
MyApp/
├── Packages/
│   ├── CoreNetwork/        → HTTP, WebSocket, interceptors
│   ├── CoreUI/             → Design system, shared components
│   ├── CoreAuth/           → Keychain, token, auth state
│   ├── FeatureHome/        → Home screen + logic
│   ├── FeatureTrading/     → Trading screen + real-time
│   ├── FeaturePortfolio/   → Portfolio + history
│   └── FeatureSettings/    → Preferences + profile
│
├── App/                    → Thin shell (composition root)
│   ├── AppDelegate.swift
│   ├── DISetup.swift       → Wire all packages
│   └── MainTabView.swift   → Import & compose features
│
└── Package.swift           → Workspace manifest
```

### Dependency Graph

```
App (thin shell)
 ├── FeatureHome      → CoreNetwork, CoreUI
 ├── FeatureTrading   → CoreNetwork, CoreUI, CoreAuth
 ├── FeaturePortfolio → CoreNetwork, CoreUI, CoreAuth
 └── FeatureSettings  → CoreUI, CoreAuth

CoreNetwork: standalone (no deps)
CoreUI: standalone
CoreAuth: depends on CoreNetwork (token refresh)
```

### Aturan Dependency

1. **Feature TIDAK boleh depend pada Feature lain** — komunikasi via Coordinator/Router
2. **Core packages = standalone** — tidak depend pada Feature
3. **App = composition root** — import semua, wire together
4. **Circular dependency = architecture smell** — refactor

---

## Peta File Level 3

```
Packages/CoreNetwork/                   // [BARU] SPM package
├── Package.swift
├── Sources/CoreNetwork/
│   ├── APIClient.swift                 // Configurable HTTP client
│   ├── WebSocketClient.swift           // Real-time bidirectional
│   └── PriceStreamSimulator.swift      // AsyncStream demo
└── Tests/CoreNetworkTests/
    └── CoreNetworkTests.swift

Views/RealtimeDemo/                     // [BARU] demo views
├── RealtimeDemoNavigation.swift        // Tab entry
├── PriceStreamView.swift               // Live price stream UI
└── ArchitectureInfoView.swift          // L3 info/documentation
```

---

## Perbandingan 3 Levels

| Aspek | L1 | L2 | L3 |
|---|---|---|---|
| DI | Manual init | DIContainer | DIContainer + per-package |
| Navigation | Per view | AppRouter | Router + per-feature coordinator |
| Network | APIService | + AuthenticatedAPI + Refresh | + WebSocket + AsyncStream |
| Modules | 1 target | 1 target + folders | Multi SPM packages |
| Testing | XCTest mock | + DI test config | + per-package test target |
| Team | 1-2 dev | 3-10 dev | 10+ dev (squads) |
| App size | 5-10 screen | 20-50 screen | 50+ screen |
| Contoh | Todo app | E-commerce | MIFX, Gojek |

---

## Aturan Architecture Level 3

1. **Setiap package punya test sendiri** — tidak bergantung main app untuk test
2. **`public` hanya yang perlu di-expose** — sisanya `internal`
3. **AsyncStream auto-cancel via `.task`** — tidak perlu manual unsubscribe
4. **Feature tidak depend Feature** — komunikasi via shared protocol/coordinator
5. **Core packages standalone** — bisa dipakai tanpa context app
6. **`continuation.onTermination`** — selalu cleanup resources
7. **`while !Task.isCancelled`** — loop harus cek cancellation
8. **Package = clear boundary** — jika butuh akses lintas package, expose via public protocol

## Urutan Belajar

1. `PriceStreamView.swift` — pahami AsyncStream consumer pattern
2. `PriceStreamSimulator.swift` (CoreNetwork) — pahami AsyncStream producer
3. `WebSocketClient.swift` (CoreNetwork) — pahami real WebSocket API
4. `APIClient.swift` (CoreNetwork) — pahami configurable client
5. `Package.swift` — pahami SPM manifest
6. `ArchitectureInfoView.swift` — recap semua konsep
