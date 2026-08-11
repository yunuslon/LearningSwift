//
//  TokenRefreshService.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import Foundation

// ============================================================================
// TokenRefreshService = handle token refresh saat expired (401).
//
// ~ Analog React Native:
//   // utils/auth.ts
//   async function refreshToken(): Promise<boolean> {
//     const refreshToken = await SecureStore.getItemAsync('refresh_token')
//     if (!refreshToken) return false
//     try {
//       const { accessToken } = await api.post('/auth/refresh', { refreshToken })
//       await SecureStore.setItemAsync('token', accessToken)
//       return true
//     } catch {
//       await SecureStore.deleteItemAsync('token')
//       return false
//     }
//   }
//
// ALUR TOKEN REFRESH:
//   1. Request ke protected endpoint
//   2. Server return 401 (token expired)
//   3. AuthenticatedAPIService detect 401
//   4. Panggil TokenRefreshService.refreshToken()
//   5. Service ambil refresh_token dari Keychain
//   6. Kirim ke /auth/refresh endpoint
//   7. Dapat token baru → simpan ke Keychain
//   8. Return true → AuthenticatedAPIService retry original request
//
// CATATAN: Ini SIMULASI — JSONPlaceholder tidak punya /auth/refresh.
// Di production, ganti simulasi dengan API call nyata.
// ============================================================================
enum TokenRefreshService {

    private static let tokenKey = "auth_token"
    private static let refreshTokenKey = "refresh_token"

    // =========================================================================
    // MARK: - Refresh Token
    //
    // Return: Bool — true = berhasil refresh, false = gagal (harus login ulang).
    //
    // ~ Analog:
    //   async function refreshToken(): Promise<boolean>
    // =========================================================================
    static func refreshToken() async -> Bool {
        print("🔄 TokenRefreshService: attempting refresh...")

        // --- SIMULASI (ganti dengan API call nyata di production) ---
        //
        // Di production, alur sebenarnya:
        //   1. let refreshToken = KeychainService.load(forKey: refreshTokenKey)
        //   2. guard let refreshToken else { return false }
        //   3. let response = try await APIService.post("/auth/refresh", body: ...)
        //   4. KeychainService.save(response.accessToken, forKey: tokenKey)
        //   5. return true
        //
        // Untuk demo, kita simulasi:
        //   - Ada refresh token → berhasil (generate token baru)
        //   - Tidak ada → gagal

        // Simulasi delay network (0.5 detik)
        try? await Task.sleep(for: .seconds(0.5))

        // Cek apakah ada token sama sekali (simulasi: token lama = refresh token)
        guard let currentToken = KeychainService.load(forKey: tokenKey),
              !currentToken.isEmpty else {
            print("   ↳ No token found — refresh failed")
            return false
        }

        // Simulasi berhasil: generate token baru dan simpan
        let newToken = "jwt_refreshed_\(UUID().uuidString)"
        KeychainService.save(newToken, forKey: tokenKey)

        print("   ↳ Token refreshed successfully")
        print("   ↳ New token: \(String(newToken.prefix(20)))...")

        return true
    }

    // =========================================================================
    // MARK: - Clear Tokens (saat logout / refresh gagal)
    //
    // ~ Analog:
    //   async function clearTokens() {
    //     await SecureStore.deleteItemAsync('token')
    //     await SecureStore.deleteItemAsync('refresh_token')
    //   }
    // =========================================================================
    static func clearTokens() {
        KeychainService.delete(forKey: tokenKey)
        KeychainService.delete(forKey: refreshTokenKey)
        print("🗑️ TokenRefreshService: all tokens cleared")
    }
}
