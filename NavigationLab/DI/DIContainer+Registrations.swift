//
//  DIContainer+Registrations.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import Foundation

// ============================================================================
// Extension DIContainer — registrasi SEMUA dependency di sini.
//
// ~ Analog NestJS:
//   @Module({
//     providers: [
//       { provide: IPostsRepo, useClass: PostsRepository },
//       { provide: IUsersRepo, useClass: UsersRepository },
//       AuthStore,
//       AppRouter,
//     ]
//   })
//   export class AppModule {}
//
// SEMUA dependency app terdaftar di 1 file ini.
// Kalau mau ganti implementasi (prod → mock), cukup ubah DI SINI.
//
// Dipanggil SEKALI saat app start (di NavigationLabApp.swift).
// ============================================================================
extension DIContainer {

    // =========================================================================
    // registerAll() — daftarkan semua dependency.
    //
    // Dipanggil di app entry point:
    //   DIContainer.shared.registerAll()
    //
    // Urutan: bottom-up (service → repository → viewmodel)
    // =========================================================================
    func registerAll() {

        // ----- SINGLETONS (shared state, 1 instance) -----

        // AppRouter — navigasi global, 1 instance untuk seluruh app.
        registerSingleton(AppRouter.self) {
            AppRouter()
        }

        // ----- TRANSIENT (buat baru tiap resolve) -----

        // Repository: protocol → concrete implementation
        // Ganti PostsRepository() dengan MockPostsRepository() untuk test/preview.
        register(PostsRepositoryProtocol.self) {
            PostsRepository()
        }

        // ViewModel: resolve dependency-nya dari container juga.
        // Di sini kita resolve PostsRepositoryProtocol → inject ke ViewModel.
        register(PostsViewModel.self) {
            let repo = DIContainer.shared.resolve(PostsRepositoryProtocol.self)
            return PostsViewModel(repository: repo)
        }
    }

    // =========================================================================
    // registerForTesting() — registrasi khusus untuk unit test.
    // Override concrete dengan mock.
    //
    // ~ Analog: jest.mock('./PostsRepository') atau TestModule di NestJS
    // =========================================================================
    func registerForTesting() {
        // Override repository dengan mock
        register(PostsRepositoryProtocol.self) {
            MockPostsRepository()
        }

        register(PostsViewModel.self) {
            let repo = DIContainer.shared.resolve(PostsRepositoryProtocol.self)
            return PostsViewModel(repository: repo)
        }

        registerSingleton(AppRouter.self) {
            AppRouter()
        }
    }
}
