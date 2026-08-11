//
//  PostsRepositoryProtocol.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import Foundation

// ============================================================================
// PostsRepositoryProtocol = INTERFACE (kontrak) untuk data source Posts.
//
// ~ Analog TypeScript:
//   interface IPostsRepository {
//     fetchAll(): Promise<Post[]>
//     fetchById(id: number): Promise<Post>
//   }
//
// KENAPA PROTOCOL (bukan langsung panggil APIService)?
//
// 1. TESTABILITY:
//    - ViewModel tidak perlu tahu data dari mana (API / mock / cache)
//    - Saat testing, inject MockRepository (data fake, tanpa network)
//    - ~ Analog: jest.mock('./api') di TS — tapi lebih eksplisit & type-safe
//
// 2. DEPENDENCY INVERSION (SOLID - D):
//    - ViewModel tergantung pada ABSTRAKSI (protocol), bukan IMPLEMENTASI (APIService)
//    - Bisa swap implementasi tanpa ubah ViewModel
//    - ~ Analog: coding to interface, bukan coding to class
//
// 3. SEPARATION OF CONCERNS:
//    - ViewModel: logic state (loading, loaded, error)
//    - Repository: cara ambil data (API, cache, database)
//    - APIService: low-level HTTP call
//
// DIAGRAM:
//   ViewModel → [Protocol] ← Repository (concrete: APIService)
//                           ← MockRepository (test: fake data)
//
// `@MainActor` TIDAK ditaruh di protocol ini.
// Repository = data layer — tidak sentuh UI, tidak perlu main thread.
// ViewModel (@MainActor) yang panggil `await repository.fetchAll()`
// → Swift otomatis kembali ke MainActor setelah await selesai.
//
// Aturan: MainActor hanya di PRESENTATION layer (ViewModel/View).
//         Data layer (Repository/Service) = nonisolated.
// ============================================================================
protocol PostsRepositoryProtocol {

    // Fetch semua posts.
    // ~ Analog: fetchAll(): Promise<Post[]>
    //
    // `async throws` = bisa gagal (network error, decode error).
    // Caller WAJIB handle dengan do/catch.
    func fetchAll() async throws -> [Post]

    // Fetch 1 post berdasarkan ID.
    // ~ Analog: fetchById(id: number): Promise<Post>
    func fetchById(id: Int) async throws -> Post
}
