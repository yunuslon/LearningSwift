//
//  DIContainer.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import Foundation

// ============================================================================
// DIContainer = Simple Dependency Injection Container.
//
// ~ Analog TypeScript / NestJS:
//   - NestJS: @Injectable() + @Module({ providers: [...] })
//   - InversifyJS: container.bind<IRepo>(TYPES.Repo).to(PostsRepository)
//   - tsyringe: @injectable() class + container.resolve(PostsRepository)
//
// KENAPA DI CONTAINER (bukan manual inject di setiap init)?
//
// 1. CENTRALIZED: semua dependency terdaftar di 1 tempat
// 2. SWAPPABLE: ganti implementasi (prod/test/staging) di 1 file
// 3. LIFECYCLE: bisa pilih singleton vs transient (buat baru tiap resolve)
// 4. SCALABLE: 50+ dependency tidak perlu pass manual satu-satu
//
// LEVEL 1 (sebelumnya): manual inject di init parameter
//   let vm = PostsViewModel(repository: PostsRepository())
//
// LEVEL 2 (sekarang): resolve dari container
//   let vm = container.resolve(PostsViewModel.self)
//
// Ini SIMPLE container tanpa library (production besar pakai Swinject/Factory).
// Cukup untuk app menengah dan belajar konsep.
//
// PATTERN:
//   1. Register: daftarkan cara BUAT dependency
//   2. Resolve: minta container KASIH instance
// ============================================================================
final class DIContainer {

    // Singleton instance — 1 container untuk seluruh app.
    // ~ Analog: NestJS AppModule / InversifyJS Container global.
    static let shared = DIContainer()

    // Storage: dictionary yang menyimpan factory closure per tipe.
    // Key = String representasi tipe (e.g. "PostsRepositoryProtocol")
    // Value = closure yang BUAT instance dependency.
    private var factories: [String: () -> Any] = [:]

    // Storage untuk singleton instances (hanya dibuat 1x).
    private var singletons: [String: Any] = [:]

    // Private init — hanya bisa pakai .shared (singleton pattern).
    private init() {}

    // =========================================================================
    // MARK: - Register (Transient — buat baru tiap resolve)
    //
    // ~ Analog NestJS: @Injectable() dengan scope DEFAULT (transient)
    //   providers: [{ provide: IPostsRepo, useClass: PostsRepository }]
    //
    // Parameter:
    //   - type: tipe yang di-register (biasanya protocol)
    //   - factory: closure yang membuat instance concrete
    // =========================================================================
    func register<T>(_ type: T.Type, factory: @escaping () -> T) {
        let key = String(describing: type)
        factories[key] = factory
    }

    // =========================================================================
    // MARK: - Register Singleton (buat 1x, reuse selamanya)
    //
    // ~ Analog NestJS: @Injectable() dengan scope SINGLETON
    //   providers: [{ provide: AuthStore, useValue: authStoreInstance }]
    //
    // Singleton cocok untuk: AuthStore, AppRouter, shared state.
    // =========================================================================
    func registerSingleton<T>(_ type: T.Type, factory: @escaping () -> T) {
        let key = String(describing: type)
        // Buat instance SEKARANG dan simpan.
        singletons[key] = factory()
    }

    // =========================================================================
    // MARK: - Resolve (minta instance dari container)
    //
    // ~ Analog NestJS: @Inject(IPostsRepo) private repo: IPostsRepo
    //   Atau: container.get<IPostsRepo>(TYPES.Repo)
    //
    // Return: T (instance yang sudah di-register).
    // Fatal error kalau belum di-register — sengaja crash agar developer sadar.
    // =========================================================================
    func resolve<T>(_ type: T.Type) -> T {
        let key = String(describing: type)

        // Cek singleton dulu
        if let singleton = singletons[key] as? T {
            return singleton
        }

        // Cek factory (transient — buat baru)
        guard let factory = factories[key] else {
            fatalError("""
                ❌ DIContainer: '\(key)' belum di-register!
                Pastikan sudah panggil container.register(\(key).self) { ... }
                di DIContainer+Registrations.swift
            """)
        }

        guard let instance = factory() as? T else {
            fatalError("❌ DIContainer: factory untuk '\(key)' return tipe yang salah")
        }

        return instance
    }

    // =========================================================================
    // MARK: - Reset (untuk testing — clear semua registrasi)
    // =========================================================================
    func reset() {
        factories.removeAll()
        singletons.removeAll()
    }
}
