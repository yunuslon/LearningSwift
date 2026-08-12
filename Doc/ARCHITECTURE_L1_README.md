# Architecture Level 1 — MVVM + Protocol + DI + Unit Test

Dokumentasi arsitektur Level 1 untuk developer React Native (TypeScript).

## Prasyarat

- Sudah paham SOLID principles (terutama D — Dependency Inversion)
- Sudah paham interface/abstract di TypeScript
- Sudah selesai modul Networking (ViewModel, APIService)

## Apa yang Berubah (Before → After)

### SEBELUM (tanpa architecture)

```
View → ViewModel → APIService (langsung, hardcode)
```

```swift
// ViewModel LANGSUNG panggil APIService — tidak testable
class PostsViewModel {
    func loadPosts() async {
        let posts: [Post] = try await APIService.fetch(path: "/posts")  // ← hardcode
    }
}
```

**Masalah:**
- Tidak bisa unit test tanpa internet
- Tidak bisa swap data source (API → cache → mock)
- Violate SOLID - D (depend on concrete, bukan abstraction)

### SESUDAH (Level 1 Architecture)

```
View → ViewModel → [Protocol] ← Repository (concrete: APIService)
                               ← MockRepository (test: fake data)
```

```swift
// ViewModel terima PROTOCOL — bisa inject apa saja
class PostsViewModel {
    private let repository: PostsRepositoryProtocol  // ← abstraksi

    init(repository: PostsRepositoryProtocol = PostsRepository()) {
        self.repository = repository
    }

    func loadPosts() async {
        let posts = try await repository.fetchAll()  // ← panggil protocol
    }
}

// PRODUCTION: pakai PostsRepository (API call nyata)
let vm = PostsViewModel()  // default = PostsRepository()

// TEST: pakai MockPostsRepository (data fake, tanpa network)
let vm = PostsViewModel(repository: MockPostsRepository())
```

---

## Konsep Utama

### 1. Protocol = Interface

| TypeScript | Swift |
|---|---|
| `interface IPostsRepository` | `protocol PostsRepositoryProtocol` |
| `fetchAll(): Promise<Post[]>` | `func fetchAll() async throws -> [Post]` |
| `class X implements Interface` | `class X: Protocol` |

```swift
protocol PostsRepositoryProtocol {
    func fetchAll() async throws -> [Post]
    func fetchById(id: Int) async throws -> Post
}
```

### 2. Concrete Implementation = Class yang Implement Interface

```swift
// PRODUCTION — pakai API asli
final class PostsRepository: PostsRepositoryProtocol {
    func fetchAll() async throws -> [Post] {
        return try await APIService.fetch(path: "/posts")
    }
}
```

### 3. Mock Implementation = Fake untuk Testing

```swift
// TEST — return data fake, tanpa network
final class MockPostsRepository: PostsRepositoryProtocol {
    var shouldFail = false
    var mockPosts: [Post] = [...]

    func fetchAll() async throws -> [Post] {
        if shouldFail { throw error }
        return mockPosts
    }
}
```

### 4. Dependency Injection = Constructor Injection

```swift
// DI via init parameter — "Poor Man's DI"
init(repository: PostsRepositoryProtocol = PostsRepository()) {
    self.repository = repository
}

// Production: default parameter → PostsRepository()
let vm = PostsViewModel()

// Test: override → MockPostsRepository()
let vm = PostsViewModel(repository: mockRepo)
```

| TypeScript | Swift |
|---|---|
| `constructor(private repo: IRepo = new Repo())` | `init(repository: Protocol = ConcreteImpl())` |
| `new ViewModel(mockRepo)` | `PostsViewModel(repository: mockRepo)` |

### 5. Unit Test = Verify Behavior Tanpa Side Effects

```swift
@Test("loadPosts success")
@MainActor
func loadPostsSuccess() async {
    // GIVEN
    let mock = MockPostsRepository()
    let vm = PostsViewModel(repository: mock)

    // WHEN
    await vm.loadPosts()

    // THEN
    if case .loaded(let posts) = vm.state {
        #expect(posts.count == 3)
    }
}
```

| Jest (TS) | Swift Testing |
|---|---|
| `describe('...')` | `@Suite("...")` |
| `it('...')` / `test('...')` | `@Test("...")` |
| `expect(x).toBe(y)` | `#expect(x == y)` |
| `expect(fn).toHaveBeenCalledTimes(1)` | `#expect(mock.callCount == 1)` |
| `jest.mock(...)` | Inject `MockRepository` via init |
| `beforeEach` / `afterEach` | Init di setiap test function |

---

## Peta File

```
Protocols/
└── PostsRepositoryProtocol.swift     // Interface (kontrak)

Repositories/
├── PostsRepository.swift             // Concrete (production: pakai API)
└── MockPostsRepository.swift         // Mock (test: data fake)

ViewModels/
└── PostViewModel.swift               // [DIUBAH] inject protocol via init

NavigationLabTests/
├── PostsViewModelTests.swift         // Test ViewModel dengan mock
└── KeychainServiceTests.swift        // Test Keychain save/load/delete
```

---

## Diagram Layer

```
┌──────────────────────────────────────────────────────┐
│ VIEW LAYER (SwiftUI)                                  │
│   PostListView, UserListView, etc.                    │
│   Responsibilities: render UI, handle user input      │
└──────────────┬───────────────────────────────────────┘
               │ @State var viewModel = PostsViewModel()
               ▼
┌──────────────────────────────────────────────────────┐
│ VIEWMODEL LAYER (@Observable)                         │
│   PostsViewModel, UsersViewModel, AuthStore           │
│   Responsibilities: state management, business logic  │
│   Dependencies: PostsRepositoryProtocol (PROTOCOL)    │
└──────────────┬───────────────────────────────────────┘
               │ repository.fetchAll()
               ▼
┌──────────────────────────────────────────────────────┐
│ REPOSITORY LAYER (Protocol + Concrete)                │
│   PostsRepository (production)                        │
│   MockPostsRepository (test)                          │
│   Responsibilities: data source abstraction           │
└──────────────┬───────────────────────────────────────┘
               │ APIService.fetch(path:)
               ▼
┌──────────────────────────────────────────────────────┐
│ SERVICE LAYER (static helpers)                        │
│   APIService, KeychainService, StorageService         │
│   Responsibilities: low-level I/O (network, disk)    │
└──────────────────────────────────────────────────────┘
```

---

## Mapping Lengkap: TypeScript → Swift Architecture

| Konsep TS | Swift | Penjelasan |
|---|---|---|
| `interface` | `protocol` | Kontrak method yang harus dipenuhi |
| `class implements Interface` | `class: Protocol` | Conform ke protocol |
| `constructor(private dep: IFoo)` | `init(dep: FooProtocol)` | DI via init |
| `new Foo(mockDep)` | `Foo(dep: MockDep())` | Inject mock |
| `jest.mock('./module')` | Inject `MockImpl` via init | Explicit mock |
| `jest.fn()` | `var callCount = 0` | Track calls manually |
| `expect(x).toBe(y)` | `#expect(x == y)` | Assertion |
| `describe / it` | `@Suite / @Test` | Test structure |
| `beforeEach` | Inline di setiap test | Setup |
| `abstract class` | `protocol` (tidak bisa instantiate) | Abstract |
| `readonly` | `let` (immutable) | Tidak bisa diubah |
| `private` | `private` | Encapsulation |

---

## Setup Test Target di Xcode

Test files (`NavigationLabTests/`) perlu **Test Target** di Xcode project:

1. **File → New → Target → iOS Unit Testing Bundle**
2. Nama: `NavigationLabTests`
3. Framework: **Swift Testing** (bukan XCTest — lebih modern)
4. Pastikan **Host Application**: `NavigationLab`
5. Drag file `PostsViewModelTests.swift` dan `KeychainServiceTests.swift` ke target ini
6. **Cmd+U** = run all tests

**PENTING — Target Membership:**
- Test files (.swift di NavigationLabTests/) harus **HANYA** di test target
- JANGAN centang main app target `NavigationLab` untuk file test
- Cara cek: klik file → File Inspector (panel kanan) → Target Membership
- ❌ `NavigationLab` (uncheck)
- ✅ `NavigationLabTests` (check)

Kalau test files masuk ke main target → error `Unable to resolve module dependency: 'Testing'` karena framework Testing hanya tersedia di Unit Testing Bundle.

**Alternatif:** Kalau test target sudah ada (Xcode kadang buat otomatis), langsung Add Files ke target yang ada.

**PENTING:** `@testable import NavigationLab` membutuhkan main target build setting **"Testability"** = YES (default di Debug).

---

## Aturan Architecture Level 1

1. **ViewModel TIDAK boleh langsung panggil APIService** — harus lewat Protocol
2. **Protocol = kontrak minimal** — hanya method yang dibutuhkan ViewModel
3. **Repository = 1 responsibility** — hanya ambil/kirim data
4. **Mock = konfigurable** — `shouldFail`, `mockData`, `callCount` untuk test scenarios
5. **DI via init** — default = production, override = test
6. **Test tanpa network** — mock tidak boleh hit server
7. **`final class`** untuk Repository & Mock — tidak perlu subclass
8. **Given/When/Then** pattern di setiap test
9. **`@MainActor` HANYA di ViewModel** — Repository/Protocol = nonisolated (data layer tidak sentuh UI)
10. **Swift handle thread transition otomatis** — saat ViewModel `await` method nonisolated, Swift kembali ke MainActor setelah selesai

## Urutan Belajar

1. `PostsRepositoryProtocol.swift` — pahami interface
2. `PostsRepository.swift` — pahami concrete implementation
3. `MockPostsRepository.swift` — pahami mock + konfigurasi
4. `PostViewModel.swift` — pahami DI via init
5. `PostsViewModelTests.swift` — pahami cara test dengan mock
6. `KeychainServiceTests.swift` — pahami test service langsung
