//
//  APIService.swift
//  NavigationLab
//
//  Created by M Yunus on 09/08/26.
//

import Foundation

// ============================================================================
// APIService = wrapper generic di atas URLSession untuk HTTP request.
//
// ~ Analog TypeScript:
//   // utils/api.ts
//   export const api = {
//     fetch: async <T>(url: string): Promise<T> => {
//       const res = await fetch(url)
//       if (!res.ok) throw new Error(`HTTP ${res.status}`)
//       return res.json() as Promise<T>
//     }
//   }
//
// ARSITEKTUR:
//   View → ViewModel → APIService → URLSession → Internet
//              ↑                          ↓
//   Model ← JSONDecoder ← data (JSON raw) ← server
//
// Kenapa `enum` tanpa case?
//   Tidak bisa di-instantiate → murni namespace untuk static function.
//   ~ Analog: export const APIService = { fetch, post } (module pattern TS).
//
// Kenapa semua method `static`?
//   Tidak perlu state antar request → murni stateless helper.
//   ~ Analog: pure function di utils/api.ts.
// ============================================================================
enum APIService {

    // Base URL API.
    // `private` = hanya dipakai di dalam enum ini.
    // Kalau pindah environment (dev/staging/prod), cukup ganti di sini.
    // ~ Analog: const BASE_URL = process.env.API_URL di TS.
    private static let baseURL = "https://jsonplaceholder.typicode.com"

    // =========================================================================
    // MARK: - APIError
    // Custom error type — lebih informatif dari generic Error.
    // ~ Analog TypeScript:
    //   class APIError extends Error {
    //     constructor(public type: 'badURL' | 'badResponse' | ...) { }
    //   }
    //
    // `LocalizedError` = protocol yang menyediakan `errorDescription`
    // agar pesan error bisa ditampilkan ke user.
    //
    // Mengapa custom error penting?
    //   - Membedakan jenis kegagalan (URL salah vs server 500 vs koneksi putus)
    //   - ViewModel bisa menampilkan pesan yang sesuai ke user
    //   - Lebih mudah di-debug daripada Error generik
    // =========================================================================
    enum APIError: LocalizedError {
        case badURL                     // URL string tidak valid
        case badResponse(Int)           // HTTP status bukan 200-299 (bawa status code)
        case decodingFailed(Error)      // JSON tidak bisa di-decode ke struct
        case networkError(Error)        // koneksi gagal, timeout, DNS, dll (URLError)

        // errorDescription = pesan yang ditampilkan ke user / developer.
        // Dipanggil otomatis lewat `error.localizedDescription`.
        // ~ Analog: error.message di JavaScript.
        var errorDescription: String? {
            switch self {
            case .badURL:
                return "URL tidak valid."
            case .badResponse(let code):
                return "Server error: HTTP \(code)"
            case .decodingFailed(let err):
                return "Gagal decode response: \(err.localizedDescription)"
            case .networkError(let err):
                return "Koneksi gagal: \(err.localizedDescription)"
            }
        }
    }

    // =========================================================================
    // MARK: - LOGGING (debug HTTP traffic)
    //
    // Helper kecil untuk mencetak request/response ke Xcode console.
    // ~ Analog: console.log di utils/api.ts (axios interceptor).
    //
    // Untuk debug yang lebih visual, gunakan Proxyman/Charles
    // (lihat NETWORKING_README.md).
    // =========================================================================
    private static func log(
        method: String,
        url: URL,
        status: Int?,
        data: Data?
    ) {
        print("🌐 \(method) \(url.absoluteString)")
        if let status {
            print("   ↳ Status: \(status)")
        }
        if let data, let text = String(data: data, encoding: .utf8) {
            // Potong supaya console tidak penuh untuk response besar.
            let preview = String(text.prefix(200))
            print("   ↳ Body: \(preview)")
        }
    }

    // =========================================================================
    // MARK: - GET Request (fetch data)
    //
    // `async throws` = function ini asynchronous DAN bisa throw error.
    // ~ Analog TypeScript:
    //   async function fetch<T>(path: string): Promise<T>
    //   (implicit throws via Promise rejection)
    //
    // Generic `<T: Codable>` = bisa decode ke tipe apapun yang Codable.
    // ~ Analog: <T>(path: string): Promise<T>
    //
    // Caller wajib: `try await APIService.fetch(...)` di dalam `do/catch` atau
    // function yang juga `throws`.
    // =========================================================================
    static func fetch<T: Codable>(path: String) async throws -> T {

        // Buat URL dari string. URL() return Optional — bisa nil kalau invalid.
        // `guard let` = early return kalau nil.
        // ~ Analog: if (!url) throw new APIError('badURL')
        guard let url = URL(string: baseURL + path) else {
            throw APIError.badURL
        }

        // URLSession.shared = singleton HTTP client (analog axios instance).
        // `.data(from: url)` = async GET request.
        // Return tuple: (Data, URLResponse) — mirip `(body, response)` di fetch API.
        //
        // `do/catch` di sini = tangkap error JARINGAN (koneksi putus, timeout)
        // dan bungkus ke APIError.networkError. Tanpa ini, URLError mentah
        // bocor ke ViewModel.
        // ~ Analog: axios.onError((e) => new APIError('network', e))
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(from: url)
        } catch {
            throw APIError.networkError(error)
        }

        // Cast URLResponse ke HTTPURLResponse untuk akses statusCode.
        // `as?` = safe cast — return Optional (nil kalau tipe tidak cocok).
        // ~ Analog: const status = res.status
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.badResponse(0)
        }

        // Log request ke console (debug).
        log(method: "GET", url: url, status: httpResponse.statusCode, data: data)

        // Validasi status code. 200...299 = success range.
        // ~ Analog: if (!res.ok) throw new Error(`HTTP ${res.status}`)
        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.badResponse(httpResponse.statusCode)
        }

        // Decode JSON Data → Swift struct.
        // `do/catch` di dalam function yang `throws` — re-throw dengan tipe kita.
        // ~ Analog: const json = await res.json() as T
        do {
            let decoded = try JSONDecoder().decode(T.self, from: data)
            return decoded
        } catch {
            // Bungkus decoding error dengan tipe kita.
            throw APIError.decodingFailed(error)
        }
    }

    // =========================================================================
    // MARK: - POST Request (kirim data)
    //
    // Contoh kirim data ke API (POST /posts).
    // ~ Analog TypeScript:
    //   async function post<T>(path: string, body: object): Promise<T>
    //
    // `body: some Codable` = parameter body bisa TIPE APA SAJA yang Codable
    // (seperti `<T>` tapi untuk parameter tunggal yang konkret).
    // =========================================================================
    static func post<T: Codable>(path: String, body: some Codable) async throws -> T {
        guard let url = URL(string: baseURL + path) else {
            throw APIError.badURL
        }

        // URLRequest = object konfigurasi request (method, headers, body).
        // `var` karena kita ubah propertinya satu per satu.
        // ~ Analog: { method: 'POST', headers: {...}, body: JSON.stringify(body) }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        // Set Content-Type header agar server tahu format body.
        // ~ Analog: headers: { 'Content-Type': 'application/json' }
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // Encode body menjadi JSON Data.
        // `try` = bisa throw (kalau body tidak bisa di-encode).
        // ~ Analog: JSON.stringify(body)
        request.httpBody = try JSONEncoder().encode(body)

        // `.data(for: request)` = kirim request dengan URLRequest (bukan hanya URL).
        // Bisa di-set timeout, caching policy, dll lewat request.
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw APIError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.badResponse(0)
        }

        log(method: "POST", url: url, status: httpResponse.statusCode, data: data)

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.badResponse(httpResponse.statusCode)
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decodingFailed(error)
        }
    }
}
