//
//  PostsRepository.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import Foundation

// ============================================================================
// PostsRepository = CONCRETE implementation dari PostsRepositoryProtocol.
// Ini implementasi NYATA yang dipakai di production — menggunakan APIService.
//
// ~ Analog TypeScript:
//   class PostsRepository implements IPostsRepository {
//     async fetchAll(): Promise<Post[]> {
//       return api.fetch<Post[]>('/posts')
//     }
//   }
//
// KENAPA PERLU CLASS TERPISAH (bukan langsung di ViewModel)?
//
// 1. Single Responsibility: Repository HANYA urusan ambil data.
//    ViewModel HANYA urusan state management.
//
// 2. Swappable: bisa ganti data source (API → cache → database)
//    tanpa ubah ViewModel sama sekali.
//
// 3. Reusable: bisa dipakai di ViewModel berbeda.
//    PostsRepository bisa dipanggil dari PostsViewModel DAN SearchViewModel.
//
// CATATAN: TIDAK pakai @MainActor — Repository adalah DATA layer.
// Hanya ViewModel (presentation layer) yang butuh MainActor.
// Swift handle thread transition otomatis saat ViewModel `await` method ini.
// ============================================================================
final class PostsRepository: PostsRepositoryProtocol {

    // =========================================================================
    // fetchAll() — ambil semua posts dari API.
    //
    // Di sini kita panggil APIService.fetch(). Tapi kalau nanti mau tambah
    // caching / offline support, cukup ubah DI SINI — ViewModel tidak tahu.
    //
    // ~ Analog:
    //   async fetchAll() {
    //     return this.apiService.fetch<Post[]>('/posts')
    //   }
    // =========================================================================
    func fetchAll() async throws -> [Post] {
        return try await APIService.fetch(path: "/posts")
    }

    // =========================================================================
    // fetchById() — ambil 1 post berdasarkan ID.
    // =========================================================================
    func fetchById(id: Int) async throws -> Post {
        return try await APIService.fetch(path: "/posts/\(id)")
    }
}
