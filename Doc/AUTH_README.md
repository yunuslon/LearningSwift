# Keychain + Auth Flow — SwiftUI untuk Developer React Native (TypeScript)

Dokumentasi lengkap Keychain & authentication flow di SwiftUI, dengan analogi React Native di setiap konsep.

## Prasyarat

- Sudah paham expo-secure-store / react-native-keychain di React Native
- Sudah selesai modul Networking (async/await, @MainActor, @Observable)
- Sudah selesai modul State Management (@Environment)

## Gambaran Besar

```
┌─────────────────────────────────────────────────────────────────┐
│                      AUTH FLOW                                    │
├──────────────┬──────────────────┬───────────────────────────────┤
│ App Start    │ Login            │ Logout                        │
├──────────────┼──────────────────┼───────────────────────────────┤
│ checkAuth()  │ login(email,pw)  │ logout()                      │
│ ↓            │ ↓                │ ↓                             │
│ Keychain     │ API → token      │ Keychain.delete()             │
│ .load(token) │ Keychain.save()  │ state = .unauthenticated      │
│ ↓            │ state = .auth    │ ↓                             │
│ ada? → auth  │ ↓                │ View → LoginView              │
│ nil? → login │ View → Protected │                               │
└──────────────┴──────────────────┴───────────────────────────────┘
```

---

## Peta File

```
Models/
└── AuthStore.swift                // @Observable auth state + login/logout/checkAuth

Services/
├── KeychainService.swift          // Keychain wrapper: save/load/delete/exists
└── APIService.swift               // (existing) — bisa attach token ke header

Views/AuthDemo/
├── AuthDemoNavigation.swift       // Conditional root: login vs protected
├── LoginView.swift                // Form login + error display
├── ProtectedView.swift            // Content setelah login + logout button
└── KeychainDemoView.swift         // Demo langsung Keychain API
```

---

## 1. Keychain — Secure Storage

### Analog React Native

| React Native | SwiftUI (KeychainService) |
|---|---|
| `SecureStore.setItemAsync(key, value)` | `KeychainService.save(value, forKey: key)` |
| `SecureStore.getItemAsync(key)` | `KeychainService.load(forKey: key)` |
| `SecureStore.deleteItemAsync(key)` | `KeychainService.delete(forKey: key)` |
| `Keychain.setGenericPassword(user, pass)` | `KeychainService.save(token, forKey: "auth")` |
| `Keychain.getGenericPassword()` | `KeychainService.load(forKey: "auth")` |
| `Keychain.resetGenericPassword()` | `KeychainService.delete(forKey: "auth")` |

### Kenapa Keychain, Bukan UserDefaults?

| | UserDefaults | Keychain |
|---|---|---|
| Enkripsi | ❌ Plain text (plist) | ✅ Hardware-encrypted |
| Persist saat uninstall | ❌ Dihapus | ✅ Tetap ada |
| Cocok untuk | Preferences, flags | Token, password, API key |
| Analog RN | AsyncStorage | SecureStore / Keychain |
| Performance | Cepat | Sedikit lebih lambat |

### API Asli vs Wrapper

```swift
// API ASLI (Security framework) — sangat verbose, C-style
let query: [String: Any] = [
    kSecClass as String: kSecClassGenericPassword,
    kSecAttrAccount as String: key,
    kSecValueData as String: data
]
let status = SecItemAdd(query as CFDictionary, nil)

// WRAPPER kita — clean & readable
KeychainService.save("jwt_token_123", forKey: "auth_token")
let token = KeychainService.load(forKey: "auth_token")
KeychainService.delete(forKey: "auth_token")
```

### KeychainService API

```swift
// Save — return Bool (berhasil/gagal)
KeychainService.save("my_secret_token", forKey: "auth_token")

// Load — return String? (nil kalau tidak ada)
if let token = KeychainService.load(forKey: "auth_token") {
    print("Token: \(token)")
}

// Delete — return Bool
KeychainService.delete(forKey: "auth_token")

// Exists — return Bool (tanpa load data)
if KeychainService.exists(forKey: "auth_token") {
    print("Sudah login")
}
```

---

## 2. AuthStore — Global Auth State

### Analog React Native

```typescript
// Zustand auth store
interface AuthStore {
  state: AuthState
  login: (email: string, password: string) => Promise<void>
  logout: () => void
  checkAuth: () => void
}

type AuthState =
  | { status: 'idle' }
  | { status: 'loading' }
  | { status: 'authenticated'; user: User }
  | { status: 'unauthenticated' }
  | { status: 'error'; message: string }
```

```swift
// SwiftUI AuthStore (identik konsepnya)
@MainActor
@Observable
class AuthStore {
    enum AuthState {
        case idle
        case loading
        case authenticated(user: AuthUser)
        case unauthenticated
        case error(String)
    }

    var state: AuthState = .idle

    func checkAuth() { ... }
    func login(email: String, password: String) async { ... }
    func logout() { ... }
    func getToken() -> String? { ... }
}
```

### Alur lengkap

```
App Start
  → AuthDemoNavigation .task { authStore.checkAuth() }
  → KeychainService.load("auth_token")
  → Token ada? → state = .authenticated → ProtectedView
  → Token nil? → state = .unauthenticated → LoginView

Login
  → User tap Login button
  → Task { await authStore.login(email, password) }
  → state = .loading → ProgressView
  → API call (simulasi) → token
  → KeychainService.save(token)
  → state = .authenticated → ProtectedView (otomatis ganti)

Logout
  → User tap Logout
  → authStore.logout()
  → KeychainService.delete("auth_token")
  → state = .unauthenticated → LoginView (otomatis ganti)
```

---

## 3. Protected Routes — Conditional Rendering

### Analog React Navigation

```typescript
// React Navigation — conditional navigator
function RootNavigator() {
  const { isLoggedIn } = useAuthStore()
  return (
    <Stack.Navigator>
      {isLoggedIn ? (
        <Stack.Screen name="Home" component={HomeScreen} />
      ) : (
        <Stack.Screen name="Login" component={LoginScreen} />
      )}
    </Stack.Navigator>
  )
}
```

```swift
// SwiftUI — conditional view berdasarkan state
struct AuthDemoNavigation: View {
    @State private var authStore = AuthStore()

    var body: some View {
        NavigationStack {
            switch authStore.state {
            case .authenticated:
                ProtectedView()          // sudah login
            case .unauthenticated, .error:
                LoginView()              // belum login
            case .loading:
                ProgressView()           // sedang proses
            case .idle:
                ProgressView()
                    .task { authStore.checkAuth() }
            }
        }
        .environment(authStore)
    }
}
```

**Keuntungan SwiftUI:** Tidak perlu `navigation.reset()` atau `popToTop()` saat logout. Cukup ubah state → SwiftUI otomatis ganti view tree.

---

## 4. Attach Token ke API Request

### Analog Axios Interceptor

```typescript
// React Native — axios interceptor
axios.interceptors.request.use(async (config) => {
  const token = await SecureStore.getItemAsync('token')
  if (token) {
    config.headers.Authorization = `Bearer ${token}`
  }
  return config
})
```

```swift
// SwiftUI — extend APIService
extension APIService {
    static func authFetch<T: Codable>(path: String, token: String) async throws -> T {
        guard let url = URL(string: baseURL + path) else {
            throw APIError.badURL
        }
        var request = URLRequest(url: url)
        // Attach Bearer token ke header
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let (data, response) = try await URLSession.shared.data(for: request)
        // ... validasi & decode sama seperti fetch biasa
    }
}

// Pemakaian
if let token = authStore.getToken() {
    let posts: [Post] = try await APIService.authFetch(path: "/posts", token: token)
}
```

---

## Perbandingan Lengkap

| Fitur | React Native | SwiftUI |
|---|---|---|
| Secure storage | expo-secure-store / react-native-keychain | `KeychainService` (wrapper Security framework) |
| Save token | `SecureStore.setItemAsync(key, val)` | `KeychainService.save(val, forKey: key)` |
| Load token | `SecureStore.getItemAsync(key)` | `KeychainService.load(forKey: key)` |
| Delete token | `SecureStore.deleteItemAsync(key)` | `KeychainService.delete(forKey: key)` |
| Auth store | Zustand / Context | `@Observable class AuthStore` |
| Auth state | Discriminated union | `enum AuthState` |
| Protected route | Conditional navigator | `switch authStore.state { }` |
| Login flow | `await api.login()` → store token | `await authStore.login()` → Keychain.save |
| Logout | Delete token → navigate('Login') | Delete token → state change → auto UI |
| Check auth on start | `useEffect(() => checkAuth(), [])` | `.task { authStore.checkAuth() }` |
| Attach token | Axios interceptor | `URLRequest.setValue("Bearer ...")` |
| Auto redirect | `navigation.reset()` | Otomatis (state = .unauth → LoginView) |

---

## Aturan Penting

1. **Token di Keychain, BUKAN UserDefaults** — UserDefaults tidak encrypted
2. **checkAuth() di app start** — cek token sebelum tampilkan UI
3. **@Environment untuk share AuthStore** — inject sekali di root, pakai di mana saja
4. **Logout = delete token + reset state** — SwiftUI otomatis ganti view
5. **Jangan simpan password di Keychain** — simpan TOKEN (password cukup kirim ke API)
6. **Keychain persist setelah uninstall** — data masih ada walau app dihapus
7. **Delete dulu sebelum save** — Keychain API tidak support update langsung (add ulang)
8. **@MainActor di AuthStore** — state change harus di main thread
9. **SecureField untuk password** — karakter di-mask otomatis

## Urutan Belajar

1. `KeychainService.swift` — pahami wrapper Keychain API
2. `KeychainDemoView.swift` — test langsung save/load/delete
3. `AuthStore.swift` — pahami auth state machine + alur
4. `LoginView.swift` — form + trigger login
5. `ProtectedView.swift` — conditional rendering + logout
6. `AuthDemoNavigation.swift` — root conditional router
