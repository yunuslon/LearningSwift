//
//  MockPostsRepository.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import Foundation

// ============================================================================
// MockPostsRepository = FAKE implementation untuk TESTING & PREVIEW.
// Tidak melakukan network call — return data fake langsung.
//
// ~ Analog TypeScript:
//   // __mocks__/postsRepository.ts
//   class MockPostsRepository implements IPostsRepository {
//     async fetchAll(): Promise<Post[]> {
//       return [{ id: 1, title: "Mock Post", ... }]
//     }
//   }
//
//   // Atau dengan jest:
//   jest.mock('./PostsRepository', () => ({
//     fetchAll: jest.fn().mockResolvedValue(mockPosts)
//   }))
//
// KENAPA BUTUH MOCK?
//
// 1. UNIT TEST: test ViewModel TANPA network (cepat, deterministic)
//    - Tidak tergantung server hidup/mati
//    - Hasil selalu sama (predictable)
//    - Bisa simulasi error (throw)
//
// 2. PREVIEW: Xcode preview bisa pakai mock (tidak perlu internet)
//
// 3. DEVELOPMENT: develop UI dulu tanpa backend ready
//    ~ Analog: MSW (Mock Service Worker) di web / mirage.js
//
// CATATAN: TIDAK pakai @MainActor — Mock juga data layer.
// Test bisa memanggil dari @MainActor context (test function @MainActor).
// ============================================================================
final class MockPostsRepository: PostsRepositoryProtocol {

    // --- Konfigurasi mock ---
    // Bisa diubah per-test untuk simulasi berbagai skenario.

    // Apakah mock harus throw error? (simulasi network gagal)
    var shouldFail = false

    // Delay simulasi (detik) — simulasi loading time
    var delay: TimeInterval = 0

    // Custom error message
    var errorMessage = "Mock error: network failure"

    // Data fake yang dikembalikan
    var mockPosts: [Post] = [
        Post(id: 1, userId: 1, title: "Mock Post 1", body: "This is mock body 1"),
        Post(id: 2, userId: 1, title: "Mock Post 2", body: "This is mock body 2"),
        Post(id: 3, userId: 2, title: "Mock Post 3", body: "This is mock body 3"),
    ]

    // --- Track calls (untuk assertion di test) ---
    // Catat berapa kali method dipanggil — berguna di test.
    // ~ Analog: jest.fn() → expect(fn).toHaveBeenCalledTimes(1)
    var fetchAllCallCount = 0
    var fetchByIdCallCount = 0
    var lastFetchedId: Int?

    // =========================================================================
    // fetchAll() — return mock data atau throw error.
    // =========================================================================
    func fetchAll() async throws -> [Post] {
        fetchAllCallCount += 1

        // Simulasi delay (kalau diset)
        if delay > 0 {
            try? await Task.sleep(for: .seconds(delay))
        }

        // Simulasi error
        if shouldFail {
            throw NSError(
                domain: "MockPostsRepository",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: errorMessage]
            )
        }

        return mockPosts
    }

    // =========================================================================
    // fetchById() — return 1 mock post atau throw error.
    // =========================================================================
    func fetchById(id: Int) async throws -> Post {
        fetchByIdCallCount += 1
        lastFetchedId = id

        if delay > 0 {
            try? await Task.sleep(for: .seconds(delay))
        }

        if shouldFail {
            throw NSError(
                domain: "MockPostsRepository",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: errorMessage]
            )
        }

        // Cari di mockPosts, atau return default
        return mockPosts.first { $0.id == id }
            ?? Post(id: id, userId: 1, title: "Mock Post \(id)", body: "Mock body")
    }
}
