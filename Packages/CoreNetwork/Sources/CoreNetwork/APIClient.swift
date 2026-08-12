//
//  APIClient.swift
//  CoreNetwork
//
// ============================================================================
// APIClient = reusable HTTP client yang bisa dipakai di app manapun.
//
// Ini versi "library-grade" dari APIService yang ada di main app.
// Bedanya: configurable, protocol-based, bisa dipakai lintas project.
//
// ~ Analog:
//   - axios.create({ baseURL, timeout, headers })
//   - Ky / Got instance di Node.js
//
// PUBLIC API (yang di-export ke consumer):
//   - APIClient (class, configurable)
//   - APIClientError (enum, error types)
//   - APIClient.get<T>(path:) → T
//   - APIClient.post<T>(path:body:) → T
// ============================================================================

import Foundation

// MARK: - Error Types (public)
public enum APIClientError: LocalizedError, Sendable {
    case badURL
    case badResponse(Int)
    case decodingFailed(Error)
    case networkError(Error)
    case unauthorized

    public var errorDescription: String? {
        switch self {
        case .badURL: return "URL tidak valid."
        case .badResponse(let code): return "HTTP \(code)"
        case .decodingFailed(let err): return "Decode gagal: \(err.localizedDescription)"
        case .networkError(let err): return "Network: \(err.localizedDescription)"
        case .unauthorized: return "Unauthorized (401)"
        }
    }
}

// MARK: - Configuration
public struct APIClientConfig: Sendable {
    public let baseURL: String
    public let timeout: TimeInterval
    public let defaultHeaders: [String: String]

    public init(
        baseURL: String,
        timeout: TimeInterval = 30,
        defaultHeaders: [String: String] = [:]
    ) {
        self.baseURL = baseURL
        self.timeout = timeout
        self.defaultHeaders = defaultHeaders
    }
}

// MARK: - APIClient
/// Configurable HTTP client — reusable across projects.
///
/// ~ Analog: `const api = axios.create({ baseURL, timeout, headers })`
public final class APIClient: Sendable {

    private let config: APIClientConfig
    private let session: URLSession

    // Init dengan konfigurasi — bisa beda per environment (dev/staging/prod).
    // ~ Analog: axios.create({ baseURL: process.env.API_URL })
    public init(config: APIClientConfig) {
        self.config = config
        let urlConfig = URLSessionConfiguration.default
        urlConfig.timeoutIntervalForRequest = config.timeout
        self.session = URLSession(configuration: urlConfig)
    }

    // =========================================================================
    // GET request
    // ~ Analog: api.get<T>('/path')
    // =========================================================================
    public func get<T: Codable & Sendable>(
        path: String,
        headers: [String: String] = [:]
    ) async throws -> T {
        let request = try buildRequest(path: path, method: "GET", headers: headers)
        return try await perform(request: request)
    }

    // =========================================================================
    // POST request
    // ~ Analog: api.post<T>('/path', body)
    // =========================================================================
    public func post<T: Codable & Sendable>(
        path: String,
        body: some Codable & Sendable,
        headers: [String: String] = [:]
    ) async throws -> T {
        var request = try buildRequest(path: path, method: "POST", headers: headers)
        request.httpBody = try JSONEncoder().encode(body)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        return try await perform(request: request)
    }

    // =========================================================================
    // Private: build URLRequest
    // =========================================================================
    private func buildRequest(
        path: String,
        method: String,
        headers: [String: String]
    ) throws -> URLRequest {
        guard let url = URL(string: config.baseURL + path) else {
            throw APIClientError.badURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method

        // Apply default headers from config
        for (key, value) in config.defaultHeaders {
            request.setValue(value, forHTTPHeaderField: key)
        }
        // Apply per-request headers (override defaults)
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }

        return request
    }

    // =========================================================================
    // Private: perform request + decode
    // =========================================================================
    private func perform<T: Codable & Sendable>(request: URLRequest) async throws -> T {
        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIClientError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIClientError.badResponse(0)
        }

        if httpResponse.statusCode == 401 {
            throw APIClientError.unauthorized
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIClientError.badResponse(httpResponse.statusCode)
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIClientError.decodingFailed(error)
        }
    }
}
