# Architecture Level 1 Cheatsheet — MVVM + Protocol + DI + Test

Ringkasan 1 halaman. Detail: lihat [ARCHITECTURE_L1_README.md](./ARCHITECTURE_L1_README.md).

## Diagram

```
View → ViewModel → [Protocol] ← Repository (API)
                               ← MockRepository (test)
```

## Protocol (Interface)

```swift
protocol PostsRepositoryProtocol {
    func fetchAll() async throws -> [Post]
    func fetchById(id: Int) async throws -> Post
}
```

## Concrete (Production)

```swift
final class PostsRepository: PostsRepositoryProtocol {
    func fetchAll() async throws -> [Post] {
        try await APIService.fetch(path: "/posts")
    }
}
```

## Mock (Test)

```swift
final class MockPostsRepository: PostsRepositoryProtocol {
    var shouldFail = false
    var mockPosts: [Post] = [...]
    var fetchAllCallCount = 0

    func fetchAll() async throws -> [Post] {
        fetchAllCallCount += 1
        if shouldFail { throw NSError(...) }
        return mockPosts
    }
}
```

## ViewModel (DI via init)

```swift
@MainActor @Observable
class PostsViewModel {
    private let repository: PostsRepositoryProtocol

    // Default = production, override = test
    init(repository: PostsRepositoryProtocol = PostsRepository()) {
        self.repository = repository
    }

    func loadPosts() async {
        state = .loading
        do {
            let posts = try await repository.fetchAll()
            state = .loaded(posts)
        } catch {
            state = .error(error.localizedDescription)
        }
    }
}
```

## Unit Test (Swift Testing)

```swift
@Suite("PostsViewModel Tests")
struct PostsViewModelTests {

    @Test("loadPosts success")
    @MainActor
    func success() async {
        // GIVEN
        let mock = MockPostsRepository()
        let vm = PostsViewModel(repository: mock)

        // WHEN
        await vm.loadPosts()

        // THEN
        if case .loaded(let posts) = vm.state {
            #expect(posts.count == 3)
            #expect(mock.fetchAllCallCount == 1)
        }
    }

    @Test("loadPosts failure")
    @MainActor
    func failure() async {
        let mock = MockPostsRepository()
        mock.shouldFail = true
        let vm = PostsViewModel(repository: mock)

        await vm.loadPosts()

        if case .error = vm.state { /* OK */ }
        else { Issue.record("Expected error") }
    }
}
```

## Mapping Jest → Swift Testing

| Jest | Swift Testing |
|---|---|
| `describe('...')` | `@Suite("...")` |
| `it('...')` / `test('...')` | `@Test("...")` |
| `expect(x).toBe(y)` | `#expect(x == y)` |
| `expect(x).toBeNull()` | `#expect(x == nil)` |
| `expect(fn).toHaveBeenCalledTimes(1)` | `#expect(mock.callCount == 1)` |
| `jest.mock(...)` | Inject mock via init |
| `beforeEach` | Setup inline per test |

## Setup Test Target

1. Xcode → File → New → Target → Unit Testing Bundle
2. Nama: `NavigationLabTests`
3. Framework: Swift Testing
4. Host App: NavigationLab
5. Add test files ke target
6. `Cmd+U` = run all tests

**⚠️ Target Membership (PENTING):**
- Saat Add Files, Xcode auto-centang main target — ini SALAH untuk test files
- Test files HANYA boleh di test target, BUKAN main app target
- Cara cek: klik file → File Inspector (panel kanan) → Target Membership
- ❌ `NavigationLab` (uncheck!)
- ✅ `NavigationLabTests` (check)
- Kalau salah → error: `No such module 'Testing'`

## Aturan

1. ViewModel tidak boleh langsung panggil APIService
2. Protocol = kontrak minimal
3. Mock harus konfigurable (shouldFail, mockData, callCount)
4. DI via init: default = production, override = test
5. Test tanpa network (mock only)
6. Pattern: Given / When / Then
7. `@testable import NavigationLab` di test files
8. `@MainActor` HANYA di ViewModel — Protocol & Repository = nonisolated
9. Default param `init(repo: Protocol = ConcreteRepo())` butuh ConcreteRepo nonisolated
