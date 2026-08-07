# Storage Cheatsheet — SwiftUI untuk Developer React Native

Ringkasan 1 halaman data persistence. Detail lengkap: lihat [STORAGE_README.md](./STORAGE_README.md).

## Tabel Mapping Cepat

| React Native | SwiftUI | Kapan |
|---|---|---|
| `AsyncStorage.setItem(k,v)` | `@AppStorage("k") var v = default` | Preference, flag |
| `AsyncStorage.getItem(k)` | Otomatis (saat declare) | |
| `AsyncStorage.removeItem(k)` | `UserDefaults.standard.removeObject(forKey:)` | |
| `JSON.stringify(obj)` | `JSONEncoder().encode(obj)` | Simpan object |
| `JSON.parse(str)` | `JSONDecoder().decode(T.self, from:)` | Load object |
| `Realm.open({ schema })` | `.modelContainer(for: Model.self)` | Setup DB |
| `useRealm()` | `@Environment(\.modelContext)` | Akses DB |
| `useQuery(Schema)` | `@Query var items: [Model]` | Fetch + auto render |
| `realm.write { add }` | `modelContext.insert(obj)` | Create |
| `realm.write { obj.x = y }` | `obj.x = y` (langsung) | Update |
| `realm.write { delete }` | `modelContext.delete(obj)` | Delete |

## @AppStorage (Key-Value)

```swift
// Declare — otomatis baca dari disk, otomatis simpan saat berubah
@AppStorage("username") private var username = ""
@AppStorage("darkMode") private var isDark = false
@AppStorage("fontSize") private var size = 14.0

// Binding ke UI (auto-persist)
TextField("Name", text: $username)
Toggle("Dark", isOn: $isDark)

// Hapus
UserDefaults.standard.removeObject(forKey: "username")
username = ""  // reset view juga
```

## Codable (Object → JSON → Disk)

```swift
// 1. Struct conform Codable
struct UserProfile: Codable {
    var name: String
    var age: Int
    var hobbies: [String]
}

// 2. Encode (simpan)
let data = try JSONEncoder().encode(profile)
UserDefaults.standard.set(data, forKey: "profile")

// 3. Decode (muat)
let data = UserDefaults.standard.data(forKey: "profile")!
let profile = try JSONDecoder().decode(UserProfile.self, from: data)
```

## StorageService (Generic Helper)

```swift
// Simpan object apapun yang Codable
StorageService.save(profile, forKey: "profile")

// Load (return Optional — nil kalau belum ada)
if let saved = StorageService.load(UserProfile.self, forKey: "profile") {
    // gunakan saved
}
```

## SwiftData (Database CRUD)

```swift
// SETUP — di NavigationLabApp.swift (1x)
WindowGroup { ContentView() }
    .modelContainer(for: TodoItem.self)

// ENTITY — Models/TodoItem.swift
@Model
class TodoItem {
    var title: String
    var isDone: Bool
    var createdAt: Date
    init(title: String, isDone: Bool = false) {
        self.title = title
        self.isDone = isDone
        self.createdAt = Date()
    }
}

// READ — auto-fetch + auto-render
@Query(sort: \TodoItem.createdAt) var todos: [TodoItem]

// CREATE
@Environment(\.modelContext) var ctx
let todo = TodoItem(title: "New")
ctx.insert(todo)

// UPDATE (langsung mutasi — auto-save)
todo.isDone = true

// DELETE
ctx.delete(todo)
```

## Kapan Pakai Apa

| Kebutuhan | Solusi |
|---|---|
| Preference (theme, flag, 1 value) | `@AppStorage` |
| Object kecil (profile, config) | `Codable` + UserDefaults |
| Banyak data + CRUD + query | `SwiftData` |
| Data sensitif (token, password) | `Keychain` (nanti) |

## Konsep Swift Baru

| Swift | JavaScript/TS | Penjelasan |
|---|---|---|
| `Codable` | `Serializable` | Protocol encode/decode |
| `do { } catch { }` | `try { } catch { }` | Error handling |
| `try expr` | (implisit) | Wajib sebelum throwing fn |
| `guard let x = y else { return }` | `if (!y) return` | Early return |
| `T?` | `T \| null` | Optional (bisa nil) |
| `if let x = opt { }` | `if (opt !== null) { }` | Unwrap optional |
| `<T: Codable>` | `<T extends Codable>` | Generic constraint |
| `T.Type` / `.self` | `typeof T` | Metatype |
| `enum` tanpa case | Module pattern | Namespace static func |
| `@Model` | `@Entity` | Database entity |
| `@Query` | `useQuery()` | Auto-fetch + render |

## Aturan Penting

1. `@AppStorage` hanya tipe primitif — String, Int, Bool, Double, URL, Data
2. `Codable` wajib `do/catch` — encode/decode bisa gagal (throw)
3. `.modelContainer(for:)` WAJIB di App level — kalau lupa = crash
4. `@Model` HARUS class — struct tidak bisa
5. Update property `@Model` = auto-save — tidak perlu `.save()` manual
6. `@Query` auto re-render — tidak perlu observer/listener
7. Destination view JANGAN punya `NavigationStack` sendiri (nested = bug)
8. Preview SwiftData butuh `.modelContainer(inMemory: true)`

## Alur Keputusan Cepat

```
Simpan apa?
├─ 1 value primitif?     → @AppStorage("key")
├─ Object/struct?         → Codable + StorageService
├─ Banyak data + CRUD?   → SwiftData (@Model + @Query)
└─ Sensitif?             → Keychain (nanti)
```
