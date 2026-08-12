//
//  PostListView.swift
//  NavigationLab
//
//  Created by M Yunus on 09/08/26.
//

import SwiftUI

// ============================================================================
// PostListView — menampilkan daftar posts dari API.
// Demonstrasi: .task, LoadState switch, pull-to-refresh, NavigationLink.
//
// ~ Analog React Native component:
//   function PostListScreen() {
//     const { state, loadPosts } = usePostsViewModel()
//     useEffect(() => { loadPosts() }, [])
//     if (state.type === 'loading') return <ActivityIndicator />
//     if (state.type === 'error') return <Text>{state.message}</Text>
//     return <FlatList data={state.posts} ... />
//   }
// ============================================================================

struct PostListView: View {

    // ViewModel di-owned oleh view ini.
    // ~ Analog: const viewModel = usePostsViewModel()
    @State private var viewModel = PostsViewModel()

    var body: some View {
        // Switch atas LoadState — render berbeda tiap case.
        // ~ Analog: kondisi render berdasarkan state type di RN.
        Group {
            switch viewModel.state {

            // --- IDLE: belum mulai ---
            case .idle:
                // Tidak ditampilkan lama — .task langsung trigger loading.
                Color.clear

            // --- LOADING: sedang fetch ---
            case .loading:
                // ProgressView = ActivityIndicator di RN.
                VStack(spacing: 12) {
                    ProgressView()
                    Text("Memuat posts...")
                        .foregroundStyle(.secondary)
                }

            // --- LOADED: data berhasil ---
            // `let posts` = extract array dari associated value enum.
            // ~ Analog: state.type === 'loaded' && state.posts.map(...)
            case .loaded(let posts):
                List(posts) { post in
                    // NavigationLink(value:) — push ke PostDetailView.
                    NavigationLink(value: post) {
                        VStack(alignment: .leading, spacing: 4) {
                            // Judul post — capitalize huruf pertama.
                            Text(post.title.capitalized)
                                .font(.headline)
                                .lineLimit(2)    // maksimal 2 baris
                            // Subtitle — potong teks panjang.
                            Text(post.body)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        .padding(.vertical, 4)
                    }
                }
                // Pull-to-refresh — hapus data lama + fetch ulang.
                // Closure bersifat `async` → bisa `await` langsung.
                // ~ Analog: onRefresh di FlatList RN.
                .refreshable {
                    await viewModel.loadPosts(isRefreshing: true)
                }

            // --- ERROR: fetch gagal ---
            case .error(let message):
                VStack(spacing: 16) {
                    Image(systemName: "wifi.exclamationmark")
                        .font(.largeTitle)
                        .foregroundStyle(.red)
                    Text("Gagal memuat data")
                        .font(.headline)
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    // Tombol retry — fetch ulang.
                    Button("Coba Lagi") {
                        Task { await viewModel.loadPosts() }
                        // Task {} = cara panggil async dari sync context (tombol).
                        // ~ Analog: () => { loadPosts().catch(console.error) }
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
            }
        }
        .navigationTitle("Posts (API)")
        // Register destination: Post → PostDetailView.
        .navigationDestination(for: Post.self) { post in
            PostDetailView(post: post)
        }
        // .task = analog useEffect(() => { fetch() }, [])
        // Dipanggil SEKALI saat view muncul.
        // Otomatis dibatalkan (cancel) saat view hilang dari layar.
        // ~ Analog: useEffect(() => { const sub = loadPosts(); return () => sub.cancel() }, [])
        .task {
            await viewModel.loadPosts()
        }
    }
}

#Preview {
    NavigationStack {
        PostListView()
    }
}
