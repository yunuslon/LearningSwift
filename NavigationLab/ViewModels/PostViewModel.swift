//
//  PostViewModel.swift
//  NavigationLab
//
//  Created by M Yunus on 09/08/26.
//

import Foundation

// ============================================================================
// PostsViewModel = layer antara View dan Data Source (MVVM pattern).
//
// PERUBAHAN LEVEL 1 (Architecture):
//   SEBELUM: ViewModel langsung panggil APIService (hardcode, tidak testable)
//   SESUDAH: ViewModel terima PROTOCOL (abstraksi) → bisa inject apapun
//
// ~ Analog TypeScript (SEBELUM):
//   class PostsViewModel {
//     async loadPosts() {
//       const posts = await apiService.fetch('/posts')  // ← hardcode
//     }
//   }
//
// ~ Analog TypeScript (SESUDAH):
//   class PostsViewModel {
//     constructor(private repository: IPostsRepository) {}  // ← inject interface
//     async loadPosts() {
//       const posts = await this.repository.fetchAll()      // ← pakai abstraksi
//     }
//   }
//
// KEUNTUNGAN:
//   1. Testable: inject MockRepository → test tanpa network
//   2. Swappable: ganti data source tanpa ubah ViewModel
//   3. SOLID - D: depend on abstraction, not implementation
//
// `@Observable` = store reaktif — property berubah → View re-render.
// `@MainActor` = semua method jalan di main thread (aman update UI).
// ============================================================================
@MainActor
@Observable
class PostsViewModel {

    // =========================================================================
    // LoadState = enum yang merepresentasikan semua kemungkinan state loading.
    // Pattern ini menggantikan 3 state terpisah (isLoading, data, error)
    // — lebih aman karena TIDAK mungkin ada kombinasi yang mustahil.
    //
    // ~ Analog TypeScript discriminated union:
    //   type LoadState =
    //     | { type: 'idle' }
    //     | { type: 'loading' }
    //     | { type: 'loaded'; posts: Post[] }
    //     | { type: 'error'; message: string }
    // =========================================================================
    enum LoadState {
        case idle                    // belum mulai (initial)
        case loading                 // sedang fetch
        case loaded([Post])          // sukses, bawa array Post (associated value)
        case error(String)           // gagal, bawa pesan error (associated value)
    }

    // --- Dependencies (injected) ---
    // ViewModel TIDAK tahu implementasi konkret — hanya tahu protocol.
    // `private let` = tidak bisa diubah setelah init, dan tidak bisa diakses dari luar.
    // ~ Analog: private readonly repository: IPostsRepository (TypeScript)
    private let repository: PostsRepositoryProtocol

    // --- State ---
    // View akan switch berdasarkan ini.
    var state: LoadState = .idle

    // =========================================================================
    // INIT — Dependency Injection via constructor.
    //
    // ~ Analog TypeScript:
    //   constructor(repository: IPostsRepository = new PostsRepository()) {
    //     this.repository = repository
    //   }
    //
    // Default value = PostsRepository() → production pakai concrete.
    // Test override = MockPostsRepository() → test pakai fake.
    //
    // Ini pattern "Poor Man's DI" — inject lewat init parameter.
    // Level 2 nanti pakai DI Container yang resolve otomatis.
    // =========================================================================
    init(repository: PostsRepositoryProtocol = PostsRepository()) {
        self.repository = repository
    }

    // =========================================================================
    // loadPosts() — fetch semua posts via repository.
    //
    // SEBELUM: let posts: [Post] = try await APIService.fetch(path: "/posts")
    // SESUDAH: let posts = try await repository.fetchAll()
    //
    // ViewModel TIDAK peduli data dari mana — API, cache, mock, database.
    // Repository yang putuskan.
    // =========================================================================
    func loadPosts() async {
        state = .loading

        do {
            // Panggil protocol method — implementasi bisa berbeda.
            // Production: PostsRepository → APIService → Internet
            // Test: MockPostsRepository → return data fake langsung
            let posts = try await repository.fetchAll()
            state = .loaded(posts)
        } catch {
            state = .error(error.localizedDescription)
        }
    }

    // =========================================================================
    // loadPost(id:) — fetch 1 post berdasarkan ID.
    // =========================================================================
    func loadPost(id: Int) async throws -> Post {
        return try await repository.fetchById(id: id)
    }
}
