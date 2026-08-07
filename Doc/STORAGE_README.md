# Data Storage — SwiftUI untuk Developer React Native

Dokumentasi lengkap data persistence di SwiftUI (iOS 17+), dengan analogi React Native di setiap konsep.

## Prasyarat

- iOS 17+ (menggunakan SwiftData — framework database modern Apple)
- Sudah paham `AsyncStorage`, `JSON.stringify`/`JSON.parse` di React Native
- Sudah selesai modul State Management (memahami `@State`, `@Environment`)

## Gambaran Besar: Opsi Storage di iOS

```
┌─────────────────────────────────────────────────────────────────────┐
│                        OPSI STORAGE iOS                             │
├─────────────────┬──────────────────┬───────────────────────────────┤
│ @AppStorage     │ Codable +        │ SwiftData                     │
│ (UserDefaults)  │ UserDefaults     │ (Database)                    │
├─────────────────┼──────────────────┼───────────────────────────────┤
│ Key-value       │ Object → JSON    │ Full database (CRUD, query,   │
│ sederhana       │ → disk           │ sort, filter, relasi)         │
├─────────────────┼──────────────────┼───────────────────────────────┤
│ String, Int,    │ Struct apapun    │ Class @Model                  │
│ Bool, Double    │ yang Codable     │ (entity/tabel)                │
├─────────────────┼──────────────────┼───────────────────────────────┤
│ AsyncStorage    │ JSON.stringify + │ Realm / WatermelonDB /        │
│ (RN)            │ AsyncStorage     │ SQLite (RN)                   │
└─────────────────┴──────────────────┴───────────────────────────────┘
```

## Kapan Pakai Apa

| Kebutuhan | Solusi | Contoh |
|---|---|---|
| Simpan preference (theme, flag) | `@AppStorage` | Dark mode, onboarding flag |
| Simpan object kecil (profile, settings) | `Codable` + `UserDefaults` | User profile, app config |
| Simpan banyak data + query + CRUD | `SwiftData` | Todo list, notes, bookmarks |
| Simpan data sensitif (token, password) | `Keychain` | Auth token, API key |

**Rule of thumb:**
- Data < 100KB, key-value → `@AppStorage`
- Data < 1MB, object terstruktur → `Codable` + `UserDefaults`
- Data banyak, relasi, perlu query → `SwiftData`
- Data rahasia → `Keychain` (nanti di modul Networking)

---

## Peta File

```
Models/
├── UserProfile.swift             // Struct Codable (untuk encode/decode demo)
└── TodoItem.swift                // @Model SwiftData entity (database)

Services/
└── StorageService.swift          // Helper generic save/load Codable

Views/StorageDemo/
├── StorageDemoNavigation.swift   // Entry point tab (NavigationStack + menu)
├── AppStorageDemoView.swift      // Demo @AppStorage / UserDefaults
├── CodableDemoView.swift         // Demo Codable + StorageService
└── TodoListView.swift            // Demo SwiftData CRUD (Todo list)
```

---

## Tahap 1 — @AppStorage (analog AsyncStorage)

### Konsep

`@AppStorage` = property wrapper yang binding langsung ke `UserDefaults`.
- **Baca**: otomatis saat app start
- **Tulis**: otomatis saat value berubah
- **Persist**: data tetap ada setelah app ditutup

| React Native (AsyncStorage) | SwiftUI (@AppStorage) |
|---|---|
| `await AsyncStorage.getItem('key')` | Otomatis saat declare `@AppStorage("key")` |
| `await AsyncStorage.setItem('key', value)` | `value = newValue` (auto-sync) |
| `await AsyncStorage.removeItem('key')` | `UserDefaults.standard.removeObject(forKey: "key")` |
| Asynchronous (butuh await) | Synchronous (instant) |
| Return `string \| null` | Return tipe yang di-declare (type-safe) |

### Tipe yang Didukung

| Tipe Swift | Contoh |
|---|---|
| `String` | `@AppStorage("name") var name = ""` |
| `Int` | `@AppStorage("count") var count = 0` |
| `Bool` | `@AppStorage("isDark") var isDark = false` |
| `Double` | `@AppStorage("fontSize") var size = 14.0` |
| `URL` | `@AppStorage("avatar") var url: URL?` |
| `Data` | `@AppStorage("raw") var data: Data?` |

### Pola Umum

```swift
// Declare (otomatis baca dari disk)
@AppStorage("username") private var username = ""

// Tulis (otomatis simpan ke disk)
username = "Yunus"

// Binding ke UI control (baca + tulis otomatis)
TextField("Name", text: $username)
Toggle("Dark", isOn: $isDarkMode)

// Hapus
UserDefaults.standard.removeObject(forKey: "username")
username = ""  // reset view juga
```

### Batasan @AppStorage

- Hanya tipe primitif (tidak bisa simpan struct/array langsung)
- Tidak ada enkripsi (jangan simpan password/token)
- Data disimpan di plist file (bisa dibaca user di device jailbreak)
- Untuk object kompleks → gunakan Codable (Tahap 2)

---

## Tahap 2 — Codable (analog JSON.stringify/parse)

### Konsep

`Codable` = protocol yang membuat struct bisa di-encode (simpan) dan di-decode (load).

```
Struct → JSONEncoder → Data (binary) → UserDefaults (disk)
                                              ↓
Struct ← JSONDecoder ← Data (binary) ← UserDefaults (disk)
```

| React Native | SwiftUI |
|---|---|
| `JSON.stringify(obj)` | `JSONEncoder().encode(obj)` → `Data` |
| `JSON.parse(str)` | `JSONDecoder().decode(Type.self, from: data)` → `Struct` |
| Return `string` | Return `Data` (binary) |
| Bisa `any` | Type-safe (harus specify tipe) |
| Tidak pernah gagal | Bisa throw error (wajib `try` + `do/catch`) |

### Membuat Struct Codable

```swift
// Cukup tambah `: Codable` — compiler otomatis generate encode/decode
struct UserProfile: Codable {
    var name: String        // → "name": "Yunus"
    var age: Int            // → "age": 25
    var hobbies: [String]   // → "hobbies": ["coding","gaming"]
}
```

### Encode (Simpan)

```swift
let profile = UserProfile(name: "Yunus", age: 25, hobbies: ["coding"])
let encoder = JSONEncoder()
let data = try encoder.encode(profile)      // struct → Data
UserDefaults.standard.set(data, forKey: "profile")  // simpan ke disk
```

### Decode (Muat)

```swift
let data = UserDefaults.standard.data(forKey: "profile")  // ambil Data
let decoder = JSONDecoder()
let profile = try decoder.decode(UserProfile.self, from: data!)  // Data → struct
```

### Error Handling (do/catch = try-catch)

```swift
do {
    let data = try encoder.encode(profile)   // bisa gagal
    UserDefaults.standard.set(data, forKey: key)
} catch {
    print("Gagal: \(error)")  // `error` = otomatis tersedia di catch
}
```

| JavaScript | Swift |
|---|---|
| `try { ... }` | `do { ... }` |
| `catch (e) { ... }` | `catch { ... }` (variable `error` otomatis) |
| `throw new Error()` | `throw SomeError()` |
| Opsional (bisa tanpa try) | WAJIB kalau function `throws` |

### Generic Function

```swift
// <T: Codable> = generic type constraint
// ~ Analog TypeScript: function save<T extends Codable>(value: T, key: string)
static func save<T: Codable>(_ value: T, forKey key: String) { ... }
static func load<T: Codable>(_ type: T.Type, forKey key: String) -> T? { ... }
```

| TypeScript | Swift |
|---|---|
| `<T extends Serializable>` | `<T: Codable>` |
| `(value: T)` | `(_ value: T)` |
| `: T \| null` | `-> T?` (Optional) |
| `Type` parameter | `T.Type` (metatype) |

---

## Tahap 3 — SwiftData (analog Realm/WatermelonDB)

### Konsep

SwiftData = framework database lokal Apple (iOS 17+). Replacement CoreData yang jauh lebih simpel.

| React Native (Realm) | SwiftUI (SwiftData) |
|---|---|
| `class Todo extends Realm.Object { schema = {...} }` | `@Model class TodoItem { var title: String; ... }` |
| `Realm.open({ schema: [Todo] })` | `.modelContainer(for: TodoItem.self)` |
| `const realm = useRealm()` | `@Environment(\.modelContext) var ctx` |
| `realm.objects(Todo)` | `@Query var todos: [TodoItem]` |
| `realm.objects(Todo).sorted('date')` | `@Query(sort: \TodoItem.createdAt)` |
| `realm.write { realm.add(todo) }` | `ctx.insert(todo)` |
| `realm.write { todo.isDone = true }` | `todo.isDone = true` (langsung) |
| `realm.write { realm.delete(todo) }` | `ctx.delete(todo)` |
| `realm.addListener(...)` (re-render) | Otomatis via `@Query` |

### Setup (1x di App level)

```swift
// NavigationLabApp.swift
import SwiftData

@main
struct NavigationLabApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
            .modelContainer(for: TodoItem.self)  // ← SETUP database
    }
}
```

**Apa yang terjadi:**
1. SwiftData membuat file SQLite di disk (otomatis)
2. Generate schema dari properties `@Model`
3. Inject `modelContext` ke seluruh view tree via Environment
4. Kalau lupa → crash saat view pakai `@Query`

### Definisi Entity (@Model)

```swift
import SwiftData

@Model
class TodoItem {
    var title: String       // kolom tabel
    var isDone: Bool        // kolom tabel
    var createdAt: Date     // kolom tabel

    init(title: String, isDone: Bool = false) {
        self.title = title
        self.isDone = isDone
        self.createdAt = Date()
    }
}
```

**Kenapa CLASS bukan STRUCT?**
- SwiftData perlu reference type (track identity, bukan value)
- Mutasi property langsung disimpan ke database
- `@Model` otomatis menambahkan: `Identifiable`, `Hashable`, `Observable`

### CRUD Operations

**CREATE:**
```swift
@Environment(\.modelContext) private var modelContext

let todo = TodoItem(title: "Belajar Swift")
modelContext.insert(todo)    // simpan ke database (auto-save)
```

**READ (Query):**
```swift
// Fetch semua + sort
@Query(sort: \TodoItem.createdAt, order: .forward) var todos: [TodoItem]

// Fetch dengan filter
@Query(filter: #Predicate<TodoItem> { $0.isDone == false })
var activeTodos: [TodoItem]
```

**UPDATE:**
```swift
todo.isDone = true           // mutasi langsung → auto-persist
todo.title = "Updated"       // tidak perlu realm.write {} — langsung
```

**DELETE:**
```swift
modelContext.delete(todo)    // hapus dari database
```

### @Query — Auto-fetch + Auto-render

`@Query` = property wrapper yang:
1. Fetch data dari database saat view muncul
2. Re-fetch otomatis saat data berubah (insert/update/delete)
3. Trigger re-render view

```swift
// Basic (fetch semua)
@Query var todos: [TodoItem]

// Dengan sort
@Query(sort: \TodoItem.createdAt, order: .reverse) var todos: [TodoItem]

// Dengan filter
@Query(filter: #Predicate<TodoItem> { $0.isDone == false }) var active: [TodoItem]

// Sort + filter
@Query(
    filter: #Predicate<TodoItem> { $0.isDone == false },
    sort: \TodoItem.createdAt
) var activeSorted: [TodoItem]
```

| Realm (RN) | SwiftData |
|---|---|
| `realm.objects('Todo').sorted('date', true)` | `@Query(sort: \TodoItem.createdAt, order: .reverse)` |
| `realm.objects('Todo').filtered('isDone == false')` | `@Query(filter: #Predicate { $0.isDone == false })` |
| `useQuery(Todo)` (re-render otomatis) | `@Query` (re-render otomatis) |

---

## Diagram Alur Keputusan

```
Mau simpan data apa?
│
├─ Preference sederhana (theme, flag, 1 value)?
│  └─ @AppStorage("key") var x = default
│
├─ Object/struct kecil (profile, settings)?
│  └─ Codable + StorageService.save/load
│
├─ Banyak data + perlu query/CRUD?
│  └─ SwiftData (@Model + @Query + modelContext)
│
└─ Data sensitif (token, password)?
   └─ Keychain (nanti di modul Networking)
```

## Perbandingan Lengkap: React Native ↔ SwiftUI Storage

| Konsep | React Native | SwiftUI |
|---|---|---|
| Key-value sederhana | `AsyncStorage.setItem/getItem` | `@AppStorage("key")` |
| Hapus key | `AsyncStorage.removeItem(key)` | `UserDefaults.standard.removeObject(forKey:)` |
| Serialize object | `JSON.stringify(obj)` | `JSONEncoder().encode(obj)` |
| Deserialize object | `JSON.parse(str)` | `JSONDecoder().decode(Type.self, from:)` |
| Database setup | `Realm.open({ schema })` | `.modelContainer(for: Model.self)` |
| Database context | `useRealm()` | `@Environment(\.modelContext)` |
| Query data | `useQuery(Schema)` | `@Query var items: [Model]` |
| Insert | `realm.write { add(obj) }` | `modelContext.insert(obj)` |
| Update | `realm.write { obj.prop = val }` | `obj.prop = val` (langsung) |
| Delete | `realm.write { delete(obj) }` | `modelContext.delete(obj)` |
| Auto re-render | Realm listener / useQuery | `@Query` (otomatis) |
| Error handling | `try/catch` | `do/catch` (wajib untuk `throws`) |
| Generic function | `<T extends Interface>` | `<T: Protocol>` |
| Nullable return | `T \| null` | `T?` (Optional) |

## Konsep Swift Baru yang Dipelajari

| Konsep | Penjelasan | Analog |
|---|---|---|
| `Codable` | Protocol encode/decode JSON | `Serializable` interface |
| `do/catch` | Error handling wajib | `try/catch` |
| `try` keyword | Wajib sebelum throwing function | Implisit di JS |
| `guard let` | Early return kalau nil | `if (!x) return` |
| `T?` (Optional) | Bisa nil | `T \| null` |
| `if let` | Unwrap optional + gunakan | `if (x !== null)` |
| `<T: Codable>` | Generic constraint | `<T extends Codable>` |
| `T.Type` / `.self` | Metatype (reference ke tipe) | `typeof T` |
| `enum` tanpa case | Namespace untuk static func | Module/object pattern |
| `@Model` | Database entity macro | `@Entity` / Realm schema |
| `@Query` | Auto-fetch + re-render | `useQuery()` |
| `\.modelContext` | Environment key untuk DB | React Context |

## Tips & Gotchas

1. **@AppStorage hanya primitif** — untuk array/struct, gunakan Codable + UserDefaults manual
2. **UserDefaults TIDAK aman** — jangan simpan password/token (pakai Keychain)
3. **UserDefaults BUKAN database** — untuk data > 1MB, gunakan SwiftData
4. **Codable butuh `do/catch`** — encode/decode bisa gagal, WAJIB handle error
5. **SwiftData butuh `.modelContainer` di App** — kalau lupa, app crash
6. **@Model HARUS class** — struct tidak bisa (SwiftData butuh reference identity)
7. **Update @Model property = auto-save** — tidak perlu `.save()` manual
8. **Nested NavigationStack = bug** — destination view JANGAN punya NavigationStack sendiri
9. **`@Query` otomatis re-render** — tidak perlu listener/observer manual
10. **Preview butuh `.modelContainer(inMemory: true)`** — agar tidak merusak data production

## Urutan Belajar yang Disarankan

1. `UserProfile.swift` — pahami Codable (struct + protocol)
2. `TodoItem.swift` — pahami @Model (entity database)
3. `StorageService.swift` — pahami generic, do/catch, encoder/decoder
4. `AppStorageDemoView.swift` — demo @AppStorage (paling simpel)
5. `CodableDemoView.swift` — demo encode/decode + simpan object
6. `TodoListView.swift` — demo SwiftData CRUD (paling kompleks)
7. `NavigationLabApp.swift` — pahami setup .modelContainer
