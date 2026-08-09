# Networking Cheatsheet — SwiftUI untuk Developer TypeScript

Ringkasan 1 halaman. Detail lengkap: lihat [NETWORKING_README.md](./NETWORKING_README.md).

## Mapping Cepat

| TypeScript | Swift |
|---|---|
| `async function f()` | `func f() async` |
| `await promise` | `try await something` |
| `fetch(url)` | `URLSession.shared.data(from: url)` |
| `fetch(url, { method: 'POST' })` | `URLSession.shared.data(for: request)` |
| `res.status` | `(res as? HTTPURLResponse)?.statusCode` |
| `res.ok` | `(200...299).contains(code)` |
| `res.json() as Post[]` | `JSONDecoder().decode([Post].self, from: data)` |
| `throw new Error()` | `throw APIError.badResponse(500)` |
| `error.message` | `error.localizedDescription` |
| `useEffect(() => { load() }, [])` | `.task { await vm.load() }` |
| `onRefresh={load}` | `.refreshable { await vm.load() }` |
| `useState<LoadState>()` | `@Observable class VM { var state }` |

## Kode Dasar — Model

```swift
struct Post: Codable, Identifiable, Hashable {
    let id: Int
    let title: String
    let body: String
}
// Codable = JSON parse. Identifiable = list. Hashable = NavigationLink(value:)
```

## Kode Dasar — APIService (URLSession)

```swift
enum APIService {
    static func fetch<T: Codable>(path: String) async throws -> T {
        guard let url = URL(string: baseURL + path) else {
            throw APIError.badURL
        }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            throw APIError.badResponse(500)
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}
```

## Kode Dasar — ViewModel (LoadState + @MainActor)

```swift
@MainActor            // ← WAJIB: update state di main thread
@Observable
class PostsViewModel {
    enum LoadState {
        case idle, loading, loaded([Post]), error(String)
    }
    var state: LoadState = .idle

    func load() async {
        state = .loading
        do {
            let posts: [Post] = try await APIService.fetch(path: "/posts")
            state = .loaded(posts)
        } catch {
            state = .error(error.localizedDescription)
        }
    }
}
```

## Kode Dasar — View

```swift
struct PostListView: View {
    @State private var vm = PostsViewModel()

    var body: some View {
        Group {
            switch vm.state {
            case .loading:    ProgressView()
            case .loaded(let posts):
                List(posts) { post in
                    NavigationLink(value: post) { Text(post.title) }
                }
                .refreshable { await vm.load() }
            case .error(let msg):
                Button("Coba Lagi") { Task { await vm.load() } }
            case .idle:       Color.clear
            }
        }
        .navigationDestination(for: Post.self) { post in PostDetailView(post: post) }
        .task { await vm.load() }   // useEffect([], [])
    }
}
```

## Cara Debug API

```swift
// Sudah ada di APIService.log()
print("🌐 GET \(url)")
print("   ↳ Status: \(status)")
print("   ↳ Body: \(preview)")
```

| Alat | Analog RN |
|---|---|
| `print` di APIService | `console.log` |
| Proxyman | Flipper Network |
| Logger (OSLog) | — |
| Instruments Network | DevTools perf |

## Aturan Penting

1. Function `throws` wajib `try` — kompiler memaksa
2. `@MainActor` di ViewModel — kalau lupa: crash "background threads"
3. `decode([Post].self)` untuk array, `decode(Post.self)` untuk single
4. `NavigationLink(value:)` butuh `Hashable`
5. URLResponse wajib di-cast `as? HTTPURLResponse` untuk statusCode
6. Destination view jangan punya NavigationStack sendiri (nested = bug)
7. `.task` auto-cancel saat view hilang — tidak perlu cleanup manual
8. Field JSON extra diabaikan — model cukup property yang dipakai

## Kapan Pakai Apa

| Butuh | Gunakan |
|---|---|
| Fetch GET | `URLSession.shared.data(from:)` |
| POST/PUT + headers | `URLRequest` + `URLSession.shared.data(for:)` |
| Custom error | `enum APIError: LocalizedError` |
| Loading state aman | `enum LoadState` |
| Update UI dari async | `@MainActor` |
| Panggil async dari tombol | `Task { await ... }` |
| Fetch saat view muncul | `.task { }` |
| Pull to refresh | `.refreshable { }` |
