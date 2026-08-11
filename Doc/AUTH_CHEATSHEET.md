# Auth Cheatsheet — SwiftUI untuk Developer React Native

Ringkasan 1 halaman. Detail lengkap: lihat [AUTH_README.md](./AUTH_README.md).

## Mapping Cepat

| React Native | SwiftUI |
|---|---|
| `SecureStore.setItemAsync(k, v)` | `KeychainService.save(v, forKey: k)` |
| `SecureStore.getItemAsync(k)` | `KeychainService.load(forKey: k)` |
| `SecureStore.deleteItemAsync(k)` | `KeychainService.delete(forKey: k)` |
| Zustand auth store | `@Observable class AuthStore` |
| Conditional navigator | `switch authStore.state { }` |
| `navigation.reset('Login')` | `state = .unauthenticated` (auto) |
| Axios interceptor | `request.setValue("Bearer \(token)")` |
| `useEffect(() => checkAuth(), [])` | `.task { authStore.checkAuth() }` |

## KeychainService

```swift
// Save
KeychainService.save("jwt_token_xyz", forKey: "auth_token")

// Load
if let token = KeychainService.load(forKey: "auth_token") { ... }

// Delete
KeychainService.delete(forKey: "auth_token")

// Exists
KeychainService.exists(forKey: "auth_token")  // → Bool
```

## AuthStore

```swift
@MainActor
@Observable
class AuthStore {
    enum AuthState {
        case idle, loading
        case authenticated(user: AuthUser)
        case unauthenticated
        case error(String)
    }
    var state: AuthState = .idle

    func checkAuth() { /* load token from Keychain */ }
    func login(email: String, password: String) async { /* API + save token */ }
    func logout() { /* delete token + reset state */ }
    func getToken() -> String? { /* read from Keychain */ }
}
```

## Protected Route (conditional rendering)

```swift
struct RootView: View {
    @State private var auth = AuthStore()

    var body: some View {
        NavigationStack {
            switch auth.state {
            case .authenticated: ProtectedView()
            case .unauthenticated, .error: LoginView()
            case .loading: ProgressView()
            case .idle:
                ProgressView().task { auth.checkAuth() }
            }
        }
        .environment(auth)
    }
}
```

## Login Flow

```swift
// Di LoginView
Button("Login") {
    Task { await authStore.login(email: email, password: password) }
}

// Di AuthStore.login()
func login(email: String, password: String) async {
    state = .loading
    let token = try await APIService.post(...)
    KeychainService.save(token, forKey: "auth_token")
    state = .authenticated(user: user)
    // → View OTOMATIS ganti ke ProtectedView
}
```

## Logout

```swift
func logout() {
    KeychainService.delete(forKey: "auth_token")
    state = .unauthenticated
    // → View OTOMATIS ganti ke LoginView (tanpa navigation.reset!)
}
```

## Attach Token ke Request

```swift
var request = URLRequest(url: url)
request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
let (data, response) = try await URLSession.shared.data(for: request)
```

## Kapan Pakai Apa

| Data | Storage |
|---|---|
| Token, password, API key | **Keychain** |
| Preferences, theme, flag | UserDefaults / @AppStorage |
| Object profile (non-sensitive) | Codable + UserDefaults |
| Banyak data + CRUD | SwiftData |

## Aturan Penting

1. Token di **Keychain**, bukan UserDefaults
2. `checkAuth()` di app start (`.task {}`)
3. Logout = delete + reset state → UI otomatis ganti
4. `@Environment` untuk share AuthStore
5. Keychain persist setelah uninstall
6. Delete dulu sebelum save (Keychain API quirk)
7. `SecureField` untuk password input
8. `@MainActor` di AuthStore
