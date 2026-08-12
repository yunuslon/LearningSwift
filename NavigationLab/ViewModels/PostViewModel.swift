//
//  PostViewModel.swift
//  NavigationLab
//
//  Created by M Yunus on 09/08/26.
//

import Foundation

// ============================================================================
// PostsViewModel = layer antara View dan APIService (MVVM pattern).
//
// ~ Analog TypeScript (custom hook):
//   function usePostsViewModel() {
//     const [state, setState] = useState<LoadState>({ type: 'idle' })
//     const loadPosts = async () => { ... }
//     return { state, loadPosts }
//   }
//
// Kenapa ViewModel terpisah dari View?
//   - View hanya urusan tampilan (render)
//   - ViewModel urusan logika (fetch, state, transform)
//   - Mudah di-test
//   - Bisa dipakai ulang di View lain
//
// CATATAN nama file: file ini bernama `PostViewModel.swift` tapi class-nya
// `PostsViewModel` (jamak). Di Swift nama file TIDAK harus sama dengan nama
// class — berbeda dengan Java yang wajib 1 file = 1 public class.
//
// `@Observable` = store reaktif — property berubah → View yang membaca re-render.
// `@MainActor`  = SEMUA method class ini dipaksa jalan di MAIN THREAD.
//
// @MainActor sangat penting di sini:
//   - URLSession fetch selesai di BACKGROUND thread
//   - Kalau state di-update dari background → SwiftUI crash/warning:
//     "Publishing changes from background threads is not allowed"
//   - @MainActor menjamin `state = .loaded(...)` selalu di main thread
//
// ~ Analog TypeScript:
//   Di JS tidak perlu pikir thread (single-threaded event loop).
//   Di RN semua setState otomatis kembali ke main thread lewat bridge.
// ============================================================================
@MainActor
@Observable
class PostsViewModel {

    // =========================================================================
    // LoadState = enum yang merepresentasikan semua kemungkinan state loading.
    // Pattern ini menggantikan 3 state terpisah (isLoading, data, error)
    // — lebih aman karena TIDAK mungkin ada kombinasi yang mustahil
    // (misal: isLoading=true DAN error="..." sekaligus).
    //
    // ~ Analog TypeScript discriminated union:
    //   type LoadState =
    //     | { type: 'idle' }
    //     | { type: 'loading' }
    //     | { type: 'loaded'; posts: Post[] }
    //     | { type: 'error'; message: string }
    //
    // Keuntungan enum vs 3 variabel terpisah:
    //   - Compiler memaksa handle semua case (switch harus exhaustive)
    //   - Tidak ada state yang saling bertentangan
    // =========================================================================
    enum LoadState {
        case idle                    // belum mulai (initial)
        case loading                 // sedang fetch
        case loaded([Post])          // sukses, bawa array Post (associated value)
        case error(String)           // gagal, bawa pesan error (associated value)
    }

    // State utama — View akan switch berdasarkan ini.
    // `var` karena nilainya berubah terus. `private(set)` bisa dipakai
    // kalau mau mencegah View menulis langsung.
    // ~ Analog: const [state, setState] = useState<LoadState>({ type: 'idle' })
    var state: LoadState = .idle

    // =========================================================================
    // loadPosts() — fetch semua posts dari API.
    //
    // `async` = function ini asynchronous, boleh pakai `await` di dalamnya.
    // ~ Analog: async function loadPosts(): Promise<void>
    //
    // Dipanggil dari `.task` di View (auto-cancel saat view hilang)
    // dan dari `.refreshable` (pull-to-refresh).
    // =========================================================================
    func loadPosts(isRefreshing: Bool = false) async {
        // Set loading state sebelum fetch dimulai.
        // ~ Analog: setState({ type: 'loading' })

        // Hanya tampilkan .loading pada INITIAL load, bukan saat refresh.
        // Kalau refresh: data lama tetap tampil, loading indicator dari .refreshable.
        if !isRefreshing {
            state = .loading
        }

        do {
            // `try await` = tunggu response, throw jika error.
            // Generic inference: karena return type di-assign ke `[Post]`,
            // compiler tahu T = [Post] — tidak perlu tulis APIService.fetch<[Post]>.
            // ~ Analog: const posts = await api.fetch<Post[]>('/posts')
            let posts: [Post] = try await APIService.fetch(path: "/posts")

            // Update state dengan data yang berhasil di-fetch.
            // ~ Analog: setState({ type: 'loaded', posts })
            state = .loaded(posts)

        } catch {
            // Tangkap error apapun (APIError atau URLError) dan update state.
            // `error.localizedDescription` = pesan human-readable.
            // ~ Analog: setState({ type: 'error', message: error.message })
            state = .error(error.localizedDescription)
        }
    }

    // =========================================================================
    // loadPost(id:) — fetch 1 post berdasarkan ID (untuk DEMO detail via API).
    //
    // Catatan: PostDetailView di project ini MENERIMA Post langsung dari
    // NavigationLink (tidak perlu fetch ulang). Function ini menunjukkan
    // pola "fetch by id" untuk kasus nyata di mana detail screen hanya
    // punya id (misal deep link) dan harus fetch datanya sendiri.
    //
    // `async throws` + return Post = caller WAJIB handle error (do/catch)
    // dan mendapat Post sebagai hasil.
    // ~ Analog: async function loadPost(id: number): Promise<Post>
    // =========================================================================
    func loadPost(id: Int) async throws -> Post {
        // `\(id)` = string interpolation untuk membangun path dinamis.
        // ~ Analog: `/posts/${id}` di TypeScript template literal.
        return try await APIService.fetch(path: "/posts/\(id)")
    }
}
