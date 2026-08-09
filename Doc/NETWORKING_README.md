# Networking — SwiftUI untuk Developer React Native (TypeScript)

Dokumentasi lengkap async/await + networking di SwiftUI, dengan analogi TypeScript di setiap konsep.

## Prasyarat

- iOS 17+ (menggunakan `@Observable` — pattern modern)
- Sudah paham `fetch`/`axios`, Promise, `async`/`await` di TypeScript
- Sudah selesai modul Swift Basics (Optional, do/catch, closures)
- Sudah selesai modul State Management (`@State`, `@Observable`)

## API yang Dipakai

**JSONPlaceholder** (`https://jsonplaceholder.typicode.com`) — public API gratis tanpa auth:
- `GET /posts` → `[Post]`
- `GET /posts/{id}` → `Post`
- `GET /users` → `[User]`

---

## Peta File

```
Models/
├── Post.swift                    // Codable + Identifiable + Hashable
└── User.swift                    // Codable + Identifiable

Services/
└── APIService.swift              // URLSession wrapper: fetch + post + error + log

ViewModels/
├── PostViewModel.swift           // PostsViewModel (MVVM layer)
└── UsersViewModel.swift          // UsersViewModel (pola sama)

Views/NetworkDemo/
├── NetworkDemoNavigation.swift   // Tab entry (NavigationStack + menu)
├── PostListView.swift            // List posts + .task + refreshable + error state
├── PostDetailView.swift          // Detail post (terima data via NavigationLink)
└── UserListView.swift            // List users (pola identik PostList)
```

---

## Konsep Utama

### 1. async/await — analog Promise

| TypeScript | Swift |
|---|---|
| `async function f() {}` | `func f() async {}` |
| `const x = await promise` | `let x = try await something` |
| `return promise` | `func f() async -> T` |
| `promise.catch(err => ...)` | `do { } catch { }` |
| `Promise<T>` (return type) | `func f() async throws -> T` |

```typescript
// TypeScript
async function getPosts(): Promise<Post[]> {
    const res = await fetch('/posts')
    if (!res.ok) throw new Error('bad response')
    return res.json()
}
```

```swift
// Swift
func getPosts() async throws -> [Post] {
    let (data, response) = try await URLSession.shared.data(from: url)
    guard (response as? HTTPURLResponse)?.statusCode == 200 else {
        throw APIError.badResponse(500)
    }
    return try JSONDecoder().decode([Post].self, from: data)
}
```

**Perbedaan penting:**
- TypeScript: function bisa `throw` tanpa ditandai (Promise rejection otomatis)
- Swift: function yang bisa error **WAJIB** ditandai `throws`, dan caller **WAJIB** `try`
- TypeScript: semua `await` → `Promise`; Swift: `await` hanya di function `async`

---

### 2. URLSession — analog fetch/axios

| TypeScript (fetch/axios) | Swift (URLSession) |
|---|---|
| `fetch(url)` | `URLSession.shared.data(from: url)` |
| `fetch(url, { method: 'POST' })` | `URLSession.shared.data(for: request)` |
| `res.status` | `(response as? HTTPURLResponse)?.statusCode` |
| `res.ok` | `(200...299).contains(statusCode)` |
| `res.json()` | `JSONDecoder().decode(T.self, from: data)` |
| `res.headers` | `request.setValue(v, forHTTPHeaderField: k)` |
| axios baseURL | `URL(string: baseURL + path)` |

**Alur lengkap request:**
```
1. Buat URL          URL(string: baseURL + path)
2. Kirim request     URLSession.shared.data(from:)  → (Data, URLResponse)
3. Cek status code   (200...299).contains(httpResponse.statusCode)
4. Decode JSON       JSONDecoder().decode(T.self, from: data)
```

---

### 3. LoadState Pattern — discriminated union untuk loading

Menggantikan 3 variable terpisah (`isLoading`, `data`, `error`):

```swift
enum LoadState {
    case idle
    case loading
    case loaded([Post])     // bawa data
    case error(String)      // bawa pesan
}
```

```typescript
// TypeScript — discriminated union yang sama
type LoadState =
  | { type: 'idle' }
  | { type: 'loading' }
  | { type: 'loaded'; posts: Post[] }
  | { type: 'error'; message: string }
```

**Keuntungan:**
- Compiler memaksa handle semua case (switch exhaustive)
- Tidak mungkin ada state mustahil (loading DAN error sekaligus)
- Rendering jadi declarative: `switch state { case ... }`

---

### 4. MVVM Pattern — ViewModel sebagai custom hook

| TypeScript (custom hook) | Swift (MVVM) |
|---|---|
| `usePostsViewModel()` | `@State private var vm = PostsViewModel()` |
| `const { state, load } = useHook()` | `@Observable class PostsViewModel` |
| `useEffect(() => { load() }, [])` | `.task { await vm.loadPosts() }` |
| `onRefresh={load}` | `.refreshable { await vm.loadPosts() }` |
| `try/catch` di dalam hook | `do/catch` di dalam ViewModel |

```
View (render only)
   ↓ memanggil
ViewModel (logic: fetch, state, transform)
   ↓ memanggil
APIService (URLSession wrapper)
   ↓
URLSession → JSONDecoder → Model
```

---

### 5. @MainActor — update UI dari thread yang benar

| TypeScript | Swift |
|---|---|
| Single-threaded — tidak perlu pikir | Multi-threaded — URLSession selesai di background thread |
| `setState()` otomatis aman | Wajib @MainActor agar update state di main thread |

```swift
@MainActor
@Observable
class PostsViewModel {
    var state: LoadState = .idle

    func loadPosts() async {
        state = .loading                     // main thread ✅
        let posts = try await APIService.fetch(path: "/posts")
        state = .loaded(posts)               // main thread ✅ (dijamin @MainActor)
    }
}
```

**Kenapa perlu @MainActor?**
- URLSession fetch selesai di background thread
- SwiftUI hanya boleh di-update dari main thread
- Tanpa @MainActor → warning/crash: *"Publishing changes from background threads is not allowed"*

---

### 6. Task — panggil async dari sync context

| Situasi | TypeScript | Swift |
|---|---|---|
| View muncul sekali | `useEffect(() => { load() }, [])` | `.task { await vm.load() }` |
| Tombol diklik | `onPress={() => { load() }}` | `Task { await vm.load() }` |
| Pull to refresh | `onRefresh={load}` | `.refreshable { await vm.load() }` |

```swift
// .task — analog useEffect
.task {
    await viewModel.loadPosts()
}
// Otomatis dibatalkan (cancelled) saat view hilang dari layar.

// Task { } — analog memulai promise tanpa menunggu
Button("Coba Lagi") {
    Task { await viewModel.loadPosts() }
}
```

---

### 7. Error Handling — custom error type

```swift
enum APIError: LocalizedError {
    case badURL
    case badResponse(Int)
    case decodingFailed(Error)
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .badURL: return "URL tidak valid."
        case .badResponse(let code): return "Server error: HTTP \(code)"
        case .decodingFailed(let err): return "Gagal decode: \(err.localizedDescription)"
        case .networkError(let err): return "Koneksi gagal: \(err.localizedDescription)"
        }
    }
}
```

| TypeScript | Swift |
|---|---|
| `class APIError extends Error` | `enum APIError: LocalizedError` |
| `new Error('bad response')` | `throw APIError.badResponse(500)` |
| `error.message` | `error.localizedDescription` |

---

### 8. Codable — decode JSON ke struct

```swift
struct Post: Codable, Identifiable, Hashable {
    let id: Int
    let userId: Int
    let title: String
    let body: String
}
```

| Konsep | TypeScript | Swift |
|---|---|---|
| Declare model | `interface Post { ... }` | `struct Post: Codable { ... }` |
| Parse array | `res.json() as Post[]` | `decode([Post].self, from: data)` |
| Parse single | `res.json() as Post` | `decode(Post.self, from: data)` |
| Abaikan field extra | Bisa (JS dynamic) | Otomatis (aman) |
| Hashable untuk nav | — | WAJIB untuk NavigationLink(value:) |
| Identifiable untuk list | `keyExtractor` | Otomatis (punya `id`) |

---

## Cara Debug API Traffic

| Tool | Analog RN | Setup |
|---|---|---|
| `print` log di APIService | `console.log` | Sudah ditambahkan di `log()` |
| Proxyman | Flipper Network tab | Install cert → lihat semua request visual |
| Charles | Charles | Alternatif Proxyman, berbayar |
| Logger (OSLog) | — | Modern, bisa filter di Xcode console |
| Instruments Network | DevTools performance | Product → Profile → Network |

**Logging di APIService** (sudah ada):
```swift
// Output di Xcode console:
// 🌐 GET https://jsonplaceholder.typicode.com/posts
//    ↳ Status: 200
//    ↳ Body: [{"userId":1,"id":1,...}]
```

---

## Contoh End-to-End

```swift
// 1. MODEL
struct Post: Codable, Identifiable, Hashable {
    let id: Int
    let title: String
    let body: String
}

// 2. SERVICE
enum APIService {
    static func fetch<T: Codable>(path: String) async throws -> T {
        guard let url = URL(string: "https://jsonplaceholder.typicode.com" + path) else {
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

// 3. VIEWMODEL
@MainActor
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

// 4. VIEW
struct PostListView: View {
    @State private var vm = PostsViewModel()

    var body: some View {
        Group {
            switch vm.state {
            case .loading:
                ProgressView()
            case .loaded(let posts):
                List(posts) { post in
                    NavigationLink(value: post) { Text(post.title) }
                }
                .refreshable { await vm.load() }
            case .error(let msg):
                Button("Coba Lagi") { Task { await vm.load() } }
            case .idle:
                Color.clear
            }
        }
        .navigationDestination(for: Post.self) { post in
            PostDetailView(post: post)
        }
        .task { await vm.load() }
    }
}
```

---

## Aturan Penting

1. **Function yang `throws` wajib `try`** — kompiler memaksa
2. **`@MainActor` untuk ViewModel** — update state dari background = crash
3. **`do/catch` di ViewModel** — jangan biarkan error bocor ke View
4. **Destination view jangan punya NavigationStack sendiri** — nested stack = bug
5. **`T` untuk NavigationLink harus Hashable** — Post punya, User (list only) tidak
6. **Decode wajib `T.self`** — `decode([Post].self, ...)` bukan `decode(Post.self, ...)` untuk array
7. **URLResponse harus di-cast ke HTTPURLResponse** — baru bisa akses statusCode
8. **`.task` auto-cancel** — tidak perlu cleanup manual seperti useEffect
9. **Model pakai `let`** — data API immutable setelah decode
10. **Field JSON extra diabaikan otomatis** — tidak perlu mapping semua field

## Urutan Belajar yang Disarankan

1. `Models/Post.swift` — pahami Codable + Hashable + Identifiable
2. `Services/APIService.swift` — pahami URLSession, APIError, generic fetch
3. `ViewModels/PostViewModel.swift` — pahami LoadState + @MainActor + @Observable
4. `Views/NetworkDemo/PostListView.swift` — pahami .task, refreshable, error state
5. `Views/NetworkDemo/PostDetailView.swift` — pahami passing data via NavigationLink
6. `Views/NetworkDemo/UserListView.swift` — bukti pola bisa dipakai ulang
