# Architecture Level 2 — Coordinator + DI Container + Token Refresh

Dokumentasi arsitektur Level 2: scalable untuk app menengah-besar.

## Prasyarat

- Sudah selesai Level 1 (Protocol + Repository + DI via init + Unit Test)
- Sudah paham Axios interceptor di React Native

## Apa yang Ditambahkan (Level 1 → Level 2)

| Level 1 | Level 2 (baru) |
|---|---|
| DI via init (manual) | DI Container (centralized, auto-resolve) |
| Navigation hardcode di View | AppRouter (centralized navigation) |
| String routes ("posts") | Destination enum (type-safe routes) |
| APIService (public only) | AuthenticatedAPIService (token + refresh) |
| — | TokenRefreshService (handle expired) |

## Diagram Arsitektur

```
┌───────────────────────────────────────────────────────────────────┐
│ APP ENTRY (NavigationLabApp)                                       │
│   → DIContainer.shared.registerAll()                               │
│   → NavigationStack(path: $router.path)                            │
└───────────────────────┬───────────────────────────────────────────┘
                        │
┌───────────────────────▼───────────────────────────────────────────┐
│ COORDINATOR LAYER                                                  │
│   AppRouter (@Observable) — navigate / goBack / popToRoot / reset  │
│   Destination (enum) — type-safe route definitions                 │
└───────────────────────┬───────────────────────────────────────────┘
                        │
┌───────────────────────▼───────────────────────────────────────────┐
│ DI CONTAINER                                                       │
│   DIContainer.shared — resolve dependencies                        │
│   register() / registerSingleton() / resolve()                     │
└───────────────────────┬───────────────────────────────────────────┘
                        │
┌───────────────────────▼───────────────────────────────────────────┐
│ PRESENTATION LAYER (@MainActor)                                    │
│   Views (SwiftUI) → ViewModel (@Observable)                        │
└───────────────────────┬───────────────────────────────────────────┘
                        │
┌───────────────────────▼───────────────────────────────────────────┐
│ DOMAIN LAYER (Protocols)                                           │
│   PostsRepositoryProtocol, etc.                                    │
└───────────────────────┬───────────────────────────────────────────┘
                        │
┌───────────────────────▼───────────────────────────────────────────┐
│ DATA LAYER                                                         │
│   PostsRepository → APIService (public)                            │
│                   → AuthenticatedAPIService (protected + token)     │
│                   → TokenRefreshService (refresh expired token)     │
│                   → KeychainService (secure storage)                │
└───────────────────────────────────────────────────────────────────┘
```

---

## Peta File Level 2

```
Coordinator/
├── AppRouter.swift                    // Centralized navigation
└── Destination.swift                  // Enum semua routes

DI/
├── DIContainer.swift                  // Simple DI container
└── DIContainer+Registrations.swift    // Register semua dependency

Services/
├── APIService.swift                   // (existing) public endpoints
├── AuthenticatedAPIService.swift      // [BARU] protected + token + refresh
├── TokenRefreshService.swift          // [BARU] handle 401 refresh
└── KeychainService.swift              // (existing) secure storage
```

---

## 1. DI Container — Centralized Dependency Management

### Analog TypeScript / NestJS

| NestJS | SwiftUI |
|---|---|
| `@Module({ providers: [...] })` | `DIContainer.registerAll()` |
| `@Injectable()` | `register(Type.self) { Instance() }` |
| `@Injectable({ scope: Scope.DEFAULT })` | `register()` (transient) |
| `@Injectable({ scope: Scope.SINGLETON })` | `registerSingleton()` |
| `@Inject(TOKEN) private dep: IDep` | `DIContainer.shared.resolve(IDep.self)` |
| `TestingModule.createTestingModule()` | `container.registerForTesting()` |

### API

```swift
// REGISTER — daftarkan cara membuat dependency
DIContainer.shared.register(PostsRepositoryProtocol.self) {
    PostsRepository()
}

// REGISTER SINGLETON — 1 instance forever
DIContainer.shared.registerSingleton(AppRouter.self) {
    AppRouter()
}

// RESOLVE — minta instance
let repo = DIContainer.shared.resolve(PostsRepositoryProtocol.self)
let router = DIContainer.shared.resolve(AppRouter.self)
```

### Lifecycle

| Tipe | Perilaku | Cocok untuk |
|---|---|---|
| Transient (`register`) | Buat baru tiap `resolve()` | Repository, ViewModel |
| Singleton (`registerSingleton`) | 1 instance, reuse | AppRouter, AuthStore, shared state |

---

## 2. AppRouter — Centralized Navigation

### Analog React Navigation

| React Navigation | SwiftUI AppRouter |
|---|---|
| `navigationRef.navigate('PostDetail', { post })` | `router.navigate(to: .postDetail(post))` |
| `navigation.goBack()` | `router.goBack()` |
| `navigation.popToTop()` | `router.popToRoot()` |
| `navigation.reset({ routes: [...] })` | `router.reset(to: .destination)` |
| `RootStackParamList` type | `enum Destination: Hashable` |
| Linking.getInitialURL() | `router.handleDeepLink(url:)` |

### Kenapa Centralized Router?

**Sebelumnya (Level 1):** Navigasi di-hardcode di setiap View
```swift
// Di PostListView.swift — navigasi logic di dalam view
NavigationLink(value: "posts") { Text("Posts") }
.navigationDestination(for: String.self) { route in
    switch route { ... }  // ← setiap view punya ini sendiri-sendiri
}
```

**Sesudah (Level 2):** Navigasi di-manage di 1 tempat
```swift
// AppRouter — 1 tempat untuk semua navigasi
router.navigate(to: .postDetail(post))

// View hanya render berdasarkan destination
.navigationDestination(for: Destination.self) { dest in
    switch dest {
    case .postList: PostListView()
    case .postDetail(let post): PostDetailView(post: post)
    ...
    }
}
```

### Destination — Type-Safe Routes

```swift
enum Destination: Hashable {
    case postList
    case postDetail(Post)    // bawa data
    case userList
    case login
    case protected
}
```

**Keuntungan vs String routes:**
- Compiler error kalau typo (bukan runtime crash)
- Parameter jelas per route (Post, User, etc)
- Autocomplete di Xcode
- Refactor aman — rename otomatis

---

## 3. AuthenticatedAPIService — Token + Refresh

### Analog Axios Interceptor

```typescript
// REQUEST interceptor — attach token
axios.interceptors.request.use(async (config) => {
    const token = await SecureStore.getItemAsync('token')
    config.headers.Authorization = `Bearer ${token}`
    return config
})

// RESPONSE interceptor — handle 401
axios.interceptors.response.use(null, async (error) => {
    if (error.response.status === 401) {
        const success = await refreshToken()
        if (success) return axios(error.config)  // retry
        else throw new AuthError('session_expired')
    }
    throw error
})
```

```swift
// SwiftUI — sama logicnya, beda syntax
enum AuthenticatedAPIService {
    static func fetch<T: Codable>(path: String) async throws -> T {
        // 1. Load token
        guard let token = KeychainService.load(forKey: "auth_token") else {
            throw AuthAPIError.notAuthenticated
        }
        // 2. Attach header
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        // 3. Send request
        let (data, response) = try await URLSession.shared.data(for: request)
        // 4. Handle 401
        if httpResponse.statusCode == 401 {
            let refreshed = await TokenRefreshService.refreshToken()
            if refreshed { return try await performRequest(...) }  // retry
            else { throw AuthAPIError.tokenExpired }
        }
        // 5. Decode
        return try JSONDecoder().decode(T.self, from: data)
    }
}
```

### Token Refresh Flow

```
Request → Server
  ↓
200? → decode → return data ✅
401? → TokenRefreshService.refreshToken()
        ↓
     success? → save new token → retry original request → return data ✅
     failed?  → throw .tokenExpired → logout user ❌
```

---

## 4. Kapan Pakai API Mana

| Endpoint | Service | Contoh |
|---|---|---|
| Public (tanpa auth) | `APIService` | Login, register, public data |
| Protected (butuh token) | `AuthenticatedAPIService` | Profile, orders, settings |

---

## Perbandingan Lengkap: Level 1 vs Level 2

| Aspek | Level 1 | Level 2 |
|---|---|---|
| DI | Manual via init param | DIContainer (centralized) |
| Navigation | Hardcode per view | AppRouter (centralized) |
| Routes | String ("posts") | Destination enum (type-safe) |
| Token | Manual attach per request | AuthenticatedAPIService (auto) |
| 401 handling | Tidak ada | TokenRefreshService (auto retry) |
| Scalability | 5-10 screen | 50+ screen |
| Team size | 1-2 developer | 3-10 developer |

---

## Setup

1. Add file ke Xcode (Coordinator/, DI/, Services/)
2. Di `NavigationLabApp.swift`, tambahkan `DIContainer.shared.registerAll()` di init
3. View yang pakai Router: resolve dari container atau inject via @Environment

**Catatan:** File ini adalah INFRASTRUCTURE — tidak mengubah tab/UI yang ada. Existing PostListView tetap jalan karena `PostsViewModel` masih punya default parameter init.

---

## Aturan Architecture Level 2

1. **DIContainer.registerAll() dipanggil SEKALI** di app start
2. **Singleton** untuk shared state (Router, AuthStore, DB connection)
3. **Transient** untuk stateless (Repository, ViewModel per screen)
4. **Destination enum** = single source of truth untuk semua route
5. **AppRouter @MainActor** — navigasi = UI concern
6. **Repository/Service nonisolated** — data layer
7. **Token refresh max 1 retry** — infinite loop protection
8. **AuthenticatedAPIService hanya untuk protected** endpoints
9. **resolve() fatal error kalau belum register** — sengaja crash agar developer sadar
10. **registerForTesting()** terpisah dari registerAll() — override dengan mock

## Urutan Belajar

1. `Destination.swift` — pahami centralized routes
2. `AppRouter.swift` — pahami navigation management
3. `DIContainer.swift` — pahami register/resolve pattern
4. `DIContainer+Registrations.swift` — pahami composition root
5. `TokenRefreshService.swift` — pahami refresh flow
6. `AuthenticatedAPIService.swift` — pahami interceptor pattern
