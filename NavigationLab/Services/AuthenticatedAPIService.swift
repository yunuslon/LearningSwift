//
//  AuthenticatedAPIService.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import Foundation

// ============================================================================
// AuthenticatedAPIService = API service yang OTOMATIS attach token ke request.
//
// ~ Analog React Native (Axios):
//   // Axios interceptor — attach token ke setiap request
//   axios.interceptors.request.use(async (config) => {
//     const token = await SecureStore.getItemAsync('token')
//     if (token) config.headers.Authorization = `Bearer ${token}`
//     return config
//   })
//
//   // Axios interceptor — handle 401 (token expired)
//   axios.interceptors.response.use(null, async (error) => {
//     if (error.response.status === 401) {
//       const newToken = await refreshToken()
//       error.config.headers.Authorization = `Bearer ${newToken}`
//       return axios(error.config)  // retry original request
//     }
//     return Promise.reject(error)
//   })
//
// Di SwiftUI kita buat class terpisah yang:
//   1. Load token dari Keychain sebelum request
//   2. Attach Bearer token ke header
//   3. Kalau dapat 401 → refresh token → retry
//
// BEDANYA dari APIService biasa:
//   - APIService: public endpoints (tanpa auth)
//   - AuthenticatedAPIService: protected endpoints (dengan token)
// ============================================================================
enum AuthenticatedAPIService {

    private static let baseURL = "https://jsonplaceholder.typicode.com"
    private static let tokenKey = "auth_token"

    // =========================================================================
    // MARK: - Error Types
    // =========================================================================
    enum AuthAPIError: LocalizedError {
        case notAuthenticated          // token tidak ada (belum login)
        case tokenExpired              // 401 — token expired
        case refreshFailed             // refresh token gagal
        case badResponse(Int)          // server error lain
        case decodingFailed(Error)     // decode gagal
        case networkError(Error)       // koneksi gagal

        var errorDescription: String? {
            switch self {
            case .notAuthenticated: return "Belum login. Silakan login terlebih dahulu."
            case .tokenExpired: return "Session expired. Silakan login ulang."
            case .refreshFailed: return "Gagal memperbarui session."
            case .badResponse(let code): return "Server error: HTTP \(code)"
            case .decodingFailed(let err): return "Gagal decode: \(err.localizedDescription)"
            case .networkError(let err): return "Koneksi gagal: \(err.localizedDescription)"
            }
        }
    }

    // =========================================================================
    // MARK: - Authenticated GET Request
    //
    // Sama seperti APIService.fetch(), TAPI:
    //   1. Load token dari Keychain
    //   2. Attach ke header Authorization: Bearer <token>
    //   3. Kalau 401 → coba refresh → retry 1x
    //
    // ~ Analog: axios.get('/protected-endpoint') (interceptor handle token)
    // =========================================================================
    static func fetch<T: Codable>(path: String) async throws -> T {
        // Load token dari Keychain.
        guard let token = KeychainService.load(forKey: tokenKey) else {
            throw AuthAPIError.notAuthenticated
        }

        // Buat request dengan token.
        let result: T = try await performRequest(path: path, token: token)
        return result
    }

    // =========================================================================
    // MARK: - Authenticated POST Request
    // =========================================================================
    static func post<T: Codable>(path: String, body: some Codable) async throws -> T {
        guard let token = KeychainService.load(forKey: tokenKey) else {
            throw AuthAPIError.notAuthenticated
        }

        guard let url = URL(string: baseURL + path) else {
            throw AuthAPIError.badResponse(0)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        // Attach token ke header.
        // ~ Analog: config.headers.Authorization = `Bearer ${token}`
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONEncoder().encode(body)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw AuthAPIError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AuthAPIError.badResponse(0)
        }

        // Handle 401 — token expired
        if httpResponse.statusCode == 401 {
            // Coba refresh token
            let refreshed = await TokenRefreshService.refreshToken()
            if refreshed {
                // Retry dengan token baru (rekursif 1x)
                return try await self.post(path: path, body: body)
            } else {
                throw AuthAPIError.tokenExpired
            }
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw AuthAPIError.badResponse(httpResponse.statusCode)
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw AuthAPIError.decodingFailed(error)
        }
    }

    // =========================================================================
    // MARK: - Private: perform request + handle 401 retry
    // =========================================================================
    private static func performRequest<T: Codable>(path: String, token: String) async throws -> T {
        guard let url = URL(string: baseURL + path) else {
            throw AuthAPIError.badResponse(0)
        }

        // Buat URLRequest dengan Authorization header.
        // ~ Analog: headers: { Authorization: `Bearer ${token}` }
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        // Log untuk debugging
        print("🔐 AUTH GET \(url.absoluteString)")
        print("   ↳ Token: \(String(token.prefix(10)))...")

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw AuthAPIError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw AuthAPIError.badResponse(0)
        }

        print("   ↳ Status: \(httpResponse.statusCode)")

        // =====================================================================
        // HANDLE 401 — Token Expired
        // ~ Analog: axios response interceptor
        //   if (error.response.status === 401) {
        //     const newToken = await refreshToken()
        //     return axios(originalConfig)  // retry
        //   }
        // =====================================================================
        if httpResponse.statusCode == 401 {
            print("   ↳ 401 Unauthorized — attempting token refresh...")

            // Coba refresh token
            let refreshed = await TokenRefreshService.refreshToken()

            if refreshed {
                // Token berhasil di-refresh — retry original request.
                guard let newToken = KeychainService.load(forKey: tokenKey) else {
                    throw AuthAPIError.refreshFailed
                }
                print("   ↳ Token refreshed — retrying original request...")
                return try await performRequest(path: path, token: newToken)
            } else {
                // Refresh gagal — user harus login ulang.
                throw AuthAPIError.tokenExpired
            }
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw AuthAPIError.badResponse(httpResponse.statusCode)
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw AuthAPIError.decodingFailed(error)
        }
    }
}
