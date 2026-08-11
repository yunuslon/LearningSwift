//
//  AuthStore.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import Foundation

// ============================================================================
// AuthStore = global store untuk authentication state.
//
// ~ Analog React Native:
//   - Zustand auth store: useAuthStore()
//   - Context: AuthContext + AuthProvider
//   - Pattern: { isLoggedIn, user, token, login(), logout() }
//
// Arsitektur:
//   AuthStore (state) ← dipakai View
//       ↕
//   KeychainService (persist token)
//       ↕
//   APIService (attach token ke request)
//
// @MainActor: semua state change di main thread (aman untuk UI).
// @Observable: SwiftUI otomatis re-render saat property berubah.
// ============================================================================
@MainActor
@Observable
class AuthStore {

    // =========================================================================
    // Auth State — semua kemungkinan state autentikasi.
    //
    // ~ Analog TypeScript:
    //   type AuthState =
    //     | { status: 'idle' }
    //     | { status: 'loading' }
    //     | { status: 'authenticated'; user: User; token: string }
    //     | { status: 'unauthenticated' }
    //     | { status: 'error'; message: string }
    // =========================================================================
    enum AuthState {
        case idle                                // belum dicek
        case loading                             // sedang proses login/check
        case authenticated(user: AuthUser)       // login berhasil
        case unauthenticated                     // belum login / logout
        case error(String)                       // login gagal
    }

    // User model sederhana untuk demo
    struct AuthUser {
        let id: Int
        let name: String
        let email: String
    }

    // --- State ---
    // View akan switch berdasarkan ini untuk tampilkan Login vs Protected screen.
    // ~ Analog: const { status } = useAuthStore()
    var state: AuthState = .idle

    // Key untuk Keychain — tempat token disimpan.
    private let tokenKey = "auth_token"
    private let userKey = "auth_user"

    // Computed: shortcut cek apakah authenticated.
    // ~ Analog: const isLoggedIn = status === 'authenticated'
    var isAuthenticated: Bool {
        if case .authenticated = state { return true }
        return false
    }

    // Computed: ambil user (nil kalau belum login).
    var currentUser: AuthUser? {
        if case .authenticated(let user) = state { return user }
        return nil
    }

    // =========================================================================
    // MARK: - Check Auth (cek token saat app start)
    //
    // Dipanggil di root view saat app pertama muncul.
    // ~ Analog:
    //   useEffect(() => {
    //     const token = await SecureStore.getItemAsync('token')
    //     if (token) { setUser(decodeToken(token)); setStatus('authenticated') }
    //     else { setStatus('unauthenticated') }
    //   }, [])
    // =========================================================================
    func checkAuth() {
        // Cek apakah token ada di Keychain.
        guard let token = KeychainService.load(forKey: tokenKey),
              !token.isEmpty else {
            state = .unauthenticated
            return
        }

        // Token ada → anggap authenticated (di real app: validate/decode JWT).
        // Load user data dari Keychain juga.
        let userName = KeychainService.load(forKey: userKey) ?? "User"
        state = .authenticated(user: AuthUser(id: 1, name: userName, email: "\(userName.lowercased())@example.com"))
    }

    // =========================================================================
    // MARK: - Login
    //
    // Simulasi login ke API. Di real app: kirim credentials ke server,
    // terima token, simpan ke Keychain.
    //
    // ~ Analog:
    //   const login = async (email, password) => {
    //     setStatus('loading')
    //     const { token, user } = await api.post('/login', { email, password })
    //     await SecureStore.setItemAsync('token', token)
    //     setUser(user); setStatus('authenticated')
    //   }
    // =========================================================================
    func login(email: String, password: String) async {
        state = .loading

        // Simulasi network delay (2 detik).
        // Di real app: ganti dengan APIService.post(path: "/login", body: credentials)
        try? await Task.sleep(for: .seconds(2))

        // Validasi sederhana (demo only).
        guard !email.isEmpty, !password.isEmpty else {
            state = .error("Email dan password wajib diisi")
            return
        }

        // Simulasi: password "123456" = berhasil, lainnya gagal.
        guard password == "123456" else {
            state = .error("Password salah (hint: 123456)")
            return
        }

        // Login berhasil — simpan token + user ke Keychain.
        let fakeToken = "jwt_\(UUID().uuidString)"
        let userName = email.components(separatedBy: "@").first ?? "User"

        KeychainService.save(fakeToken, forKey: tokenKey)
        KeychainService.save(userName, forKey: userKey)

        state = .authenticated(user: AuthUser(
            id: 1,
            name: userName.capitalized,
            email: email
        ))
    }

    // =========================================================================
    // MARK: - Logout
    //
    // Hapus token dari Keychain, reset state.
    //
    // ~ Analog:
    //   const logout = async () => {
    //     await SecureStore.deleteItemAsync('token')
    //     setUser(null); setStatus('unauthenticated')
    //   }
    // =========================================================================
    func logout() {
        // Hapus semua auth data dari Keychain.
        KeychainService.delete(forKey: tokenKey)
        KeychainService.delete(forKey: userKey)

        state = .unauthenticated
    }

    // =========================================================================
    // MARK: - Get Token (untuk attach ke API request)
    //
    // Dipanggil oleh APIService sebelum setiap request yang butuh auth.
    // ~ Analog: axios interceptor yang attach Bearer token ke header.
    //
    //   axios.interceptors.request.use(config => {
    //     const token = await SecureStore.getItemAsync('token')
    //     config.headers.Authorization = `Bearer ${token}`
    //     return config
    //   })
    // =========================================================================
    func getToken() -> String? {
        return KeychainService.load(forKey: tokenKey)
    }
}
