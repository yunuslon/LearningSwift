# Architecture Level 2 Cheatsheet — Coordinator + DI Container + Token Refresh

Ringkasan 1 halaman. Detail: lihat [ARCHITECTURE_L2_README.md](./ARCHITECTURE_L2_README.md).

## Diagram

```
App Start → DIContainer.registerAll()
         → AppRouter (singleton)

NavigationStack(path: $router.path)
  → .navigationDestination(for: Destination.self)
  → switch destination { case .postList: PostListView() ... }

AuthenticatedAPIService.fetch(path:)
  → Load token from Keychain
  → Attach Bearer header
  → 401? → TokenRefreshService.refreshToken() → retry
```

## DI Container

```swift
// Register (di app start)
DIContainer.shared.registerAll()

// Resolve (di manapun butuh dependency)
let vm = DIContainer.shared.resolve(PostsViewModel.self)
let router = DIContainer.shared.resolve(AppRouter.self)
```

## Registrations

```swift
extension DIContainer {
    func registerAll() {
        // Singleton (1 instance)
        registerSingleton(AppRouter.self) { AppRouter() }

        // Transient (buat baru tiap resolve)
        register(PostsRepositoryProtocol.self) { PostsRepository() }
        register(PostsViewModel.self) {
            let repo = DIContainer.shared.resolve(PostsRepositoryProtocol.self)
            return PostsViewModel(repository: repo)
        }
    }
}
```

## Destination (Centralized Routes)

```swift
enum Destination: Hashable {
    case postList
    case postDetail(Post)
    case userList
    case login
    case protected
}
```

## AppRouter (Centralized Navigation)

```swift
@MainActor @Observable
class AppRouter {
    var path = NavigationPath()

    func navigate(to destination: Destination) { path.append(destination) }
    func goBack() { path.removeLast() }
    func popToRoot() { path = NavigationPath() }
    func reset(to destination: Destination) { path = NavigationPath(); path.append(destination) }
}
```

## AuthenticatedAPIService

```swift
// Otomatis: load token → attach header → handle 401 → refresh → retry
let posts: [Post] = try await AuthenticatedAPIService.fetch(path: "/posts")
```

## Token Refresh Flow

```
Request → 401 → TokenRefreshService.refreshToken()
                  → Load refresh token from Keychain
                  → Call /auth/refresh
                  → Save new token
                  → Return true → retry original request
                  → Return false → throw .tokenExpired → login ulang
```

## Mapping TS → Swift

| TypeScript / NestJS | Swift |
|---|---|
| `@Module({ providers })` | `DIContainer.registerAll()` |
| `@Injectable()` | `register(Type.self) { }` |
| `container.resolve()` | `DIContainer.shared.resolve(T.self)` |
| Axios request interceptor | `AuthenticatedAPIService` (attach token) |
| Axios response interceptor 401 | `if statusCode == 401 { refresh + retry }` |
| `navigationRef.navigate()` | `router.navigate(to: .destination)` |
| `RootStackParamList` | `enum Destination: Hashable` |
| Singleton scope | `registerSingleton()` |
| Transient scope | `register()` |

## Aturan

1. `DIContainer.registerAll()` dipanggil SEKALI di app start
2. Singleton untuk shared state (Router, AuthStore)
3. Transient untuk stateless (Repository, ViewModel)
4. `Destination` enum = single source of truth untuk routes
5. AppRouter @MainActor (navigasi = UI concern)
6. Repository/Service tetap nonisolated (data layer)
7. Token refresh max 1 retry — kalau gagal, force logout
8. `AuthenticatedAPIService` untuk protected endpoints saja
