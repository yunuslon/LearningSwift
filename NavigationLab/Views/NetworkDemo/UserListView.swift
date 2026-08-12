//
//  UserListView.swift
//  NavigationLab
//
//  Created by M Yunus on 09/08/26.
//

import SwiftUI

// ============================================================================
// UserListView — menampilkan daftar users dari API /users.
//
// Pola SAMA dengan PostListView — demonstrasi REUSABILITY pola LoadState.
// Begitu kamu paham PostListView, semua screen list API tinggal copy-paste
// dan ganti: tipe model (User), endpoint path, dan baris render.
//
// ~ Analog React Native:
//   function UserListScreen() {
//     const { state, loadUsers } = useUsersViewModel()
//     useEffect(() => { loadUsers() }, [])
//     if (state.type === 'loading') return <ActivityIndicator />
//     if (state.type === 'error') return <Text>{state.message}</Text>
//     return <FlatList data={state.users} renderItem={({item}) => ...} />
//   }
// ============================================================================
struct UserListView: View {

    // ViewModel di-owned view ini — state + logic fetch.
    // ~ Analog: const viewModel = useUsersViewModel()
    @State private var viewModel = UsersViewModel()

    var body: some View {
        // Group = container kosong (tidak menambah layout), hanya untuk
        // membungkus switch agar modifier di bawahnya berlaku ke semua case.
        // ~ Analog: fragment <>...</> di React.
        Group {
            switch viewModel.state {

            // --- IDLE: belum mulai ---
            case .idle:
                // View transparan — .task langsung set .loading seketika.
                Color.clear

            // --- LOADING: sedang fetch ---
            case .loading:
                VStack(spacing: 12) {
                    ProgressView()          // ActivityIndicator di RN
                    Text("Memuat users...")
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            // --- LOADED: data berhasil ---
            // `let users` = extract array dari associated value enum.
            // ~ Analog: state.type === 'loaded' && state.users.map(...)
            case .loaded(let users):
                List(users) { user in
                    // Tidak ada navigasi ke detail — cukup tampilkan info.
                    VStack(alignment: .leading, spacing: 4) {
                        // Label = icon + teks dalam satu baris (SF Symbol).
                        Label(user.name, systemImage: "person.fill")
                            .font(.headline)
                        Label(user.email, systemImage: "envelope")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Label(user.phone, systemImage: "phone")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                // Pull-to-refresh — swipe ke bawah dari atas list.
                // Closure async → bisa `await` langsung.
                // ~ Analog: refreshControl / onRefresh di FlatList RN.
                .refreshable {
                    await viewModel.loadUsers(isRefreshing: true)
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
                    // Tombol retry — panggil ulang load.
                    Button("Coba Lagi") {
                        // Task {} = cara memanggil async dari context SYNC
                        // (callback tombol bukan async).
                        // ~ Analog: () => { loadUsers().catch(console.error) }
                        Task { await viewModel.loadUsers() }
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
            }
        }
        .navigationTitle("Users (API)")
        // .task = analog useEffect(() => { fetch() }, [])
        // Dipanggil sekali saat view muncul, otomatis dibatalkan saat view hilang.
        // Karena viewModel @MainActor, closure di sini aman untuk UI.
        .task {
            await viewModel.loadUsers()
        }
    }
}

#Preview {
    NavigationStack {
        UserListView()
    }
}
