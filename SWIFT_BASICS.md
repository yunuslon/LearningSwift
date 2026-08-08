# Dasar Swift — untuk Developer React Native yang Expert TypeScript

Dokumentasi dasar bahasa Swift, ditulis khusus untuk developer yang sudah senior di **TypeScript/React Native**. Fokus pada **perbedaan** — yang sama cukup tabel ringkas, yang beda dijelaskan detail.

---

## Bagian A — Yang SAMA (cukup ringkas, tidak perlu dipelajari dalam-dalam)

Konsep-konsep berikut sudah kamu kuasai dari TypeScript. Sintaksnya beda tipis, konsepnya identik.

| Konsep | TypeScript | Swift |
|---|---|---|
| Variabel mutable | `let x = 1` (bisa di-reassign) | `var x = 1` |
| Variabel immutable | `const x = 1` | `let x = 1` |
| Type annotation | `name: string` | `name: String` |
| Type inference | `const x = 5` → `number` | `let x = 5` → `Int` |
| Optional chaining | `user?.profile?.name` | `user?.profile?.name` |
| Nullish coalescing | `a ?? b` | `a ?? b` |
| Ternary | `cond ? a : b` | `cond ? a : b` |
| Array methods | `map`, `filter`, `reduce` | `map`, `filter`, `reduce` (nama sama) |
| Find | `arr.find(x => x.id === 1)` | `arr.first(where: { $0.id == 1 })` |
| Includes | `arr.includes(x)` | `arr.contains(x)` |
| String concat/template | `` `${name} is ${age}` `` | `"\(name) is \(age)"` |
| Error handling | `try { } catch { }` | `do { } catch { }` |
| Throw error | `throw new Error("x")` | `throw SomeError()` |
| Generics | `function f<T extends Foo>(x: T)` | `func f<T: Foo>(_ x: T)` |
| Interface/implement | `interface X; class A implements X` | `protocol X; struct A: X` |
| Type assertion | `value as Type` | `value as? Type` (safe) |
| Class | `class A { constructor() {} }` | `class A { init() {} }` |
| Enum dasar | `enum Color { Red, Green }` | `enum Color { case red, green }` |
| Private/public | `private`, `public` | `private`, `public` |
| Async/await | `async fn`, `await` | `async func`, `await` |
| Template literal types | (ada di TS) | Tidak ada — pakai computed property |
| Strict null checks | `strict: true` (opsional) | Selalu aktif (default) |

**Kesimpulan Bagian A:** Kalau kamu sudah paham TS, ~60% Swift sudah kamu kuasai. Fokus belajar di **Bagian B** — tempat kesalahpahaman muncul.

---

## Bagian B — Yang BEDA (detail)

### 1. Optional — lebih ketat dari `T | null`

**Perbedaan inti:** Di TypeScript, `T | null` *boleh* diabaikan — error baru muncul saat runtime (atau strictNullChecks). Di Swift, kompiler **memaksa** kamu menangani `nil` sebelum bisa memakai nilainya. Ini bukan saran — ini error compile.

```typescript
// TypeScript
const name: string | null = getUserName();
console.log(name.length);       // ❌ runtime crash kalau name = null
```

```swift
// Swift
let name: String? = getUserName()
print(name.count)               // ❌ COMPILE ERROR: "Value of optional type 'String?' must be unwrapped"
```

**4 cara unwrap — peta kapan pakai apa:**

| Cara | Sintaks | Kapan Pakai | Analog TS |
|---|---|---|---|
| `if let` | `if let x = opt { }` | Cek & pakai sekali, scope lokal | `if (x !== null) { use(x) }` |
| `guard let` | `guard let x = opt else { return }` | Pakai terus setelah cek (early return) | `const x = opt; if (!x) return;` |
| `??` | `opt ?? defaultValue` | Default value | `opt ?? defaultValue` |
| `!` | `opt!` | **Paksa** — hanya jika 100% yakin | `opt as string` (unsafe cast) |

```swift
// if let — paling umum, scope terbatas
if let name = optionalName {
    print("Halo \(name)")   // name cuma tersedia DI SINI
}

// guard let — membawa value keluar scope
func greet() {
    guard let name = optionalName else {
        return  // nil → keluar function lebih awal
    }
    print("Halo \(name)")   // name tersedia di sini
}

// ?? — default
let displayName = optionalName ?? "Anonim"

// ! — force unwrap (HINDARI kecuali benar-benar yakin)
let sure = optionalName!
```

**Aturan mental:** `if let`/`guard let` = Type narrowing (`if (x !== null)`), tapi *selalu* di-enforce oleh compiler.

---

### 2. Struct vs Class — konsep yang TIDAK ADA di TypeScript

**Ini yang paling sering membingungkan orang TS.** Di TypeScript, semua object adalah reference type — assign variable = share reference yang sama.

| | TypeScript | Swift `struct` | Swift `class` |
|---|---|---|---|
| Type | Semua object = reference | **Value** (copy) | **Reference** (share) |
| Assign `let b = a` | `b` dan `a` tunjuk objek SAMA | `b` dapat **copy** terpisah | `b` dan `a` tunjuk objek SAMA |
| Mutasi `a.x = 2` | Berpengaruh ke `b` | Tidak (b punya copy) | Berpengaruh ke `b` |
| Bisa di-extend | Ya (semua) | Ya (`extension`) | Ya |
| Inheritance | Ya | **Tidak** (protocol saja) | Ya |

```typescript
// TypeScript — reference type
const a = { x: 1 };
const b = a;          // b = referensi yang sama
a.x = 2;
console.log(b.x);     // 2  ← berubah!
```

```swift
// Swift struct — VALUE type (copy)
var a = Point(x: 1)
var b = a             // b = COPY terpisah
a.x = 2
print(b.x)            // 1  ← tidak berubah!
```

**Kenapa ini penting di SwiftUI:**

| Konteks | Pakai | Alasan |
|---|---|---|
| SwiftUI View | `struct` | Value type = predictable re-render, ringan |
| SwiftData model | `class` + `@Model` | Butuh identity tracking (reference yang sama) |
| Data biasa (model) | `struct` | Nilai sederhana, tidak perlu shared |
| Store/shared state | `class` | Butuh dibagikan banyak tempat |

**`mutating`:** Struct method yang mengubah property harus ditandai `mutating` — karena struct adalah value, method "mutasi" sebenarnya membuat copy baru.

```swift
struct Counter {
    var value = 0
    mutating func increment() {   // wajib `mutating`
        value += 1
    }
}
```

---

### 3. Parameter Labels — tidak ada di TypeScript

Di TypeScript hanya ada satu nama parameter. Di Swift ada **dua**: label eksternal (dipakai caller) dan nama internal (dipakai dalam function).

```typescript
// TypeScript
function greet(name: string, age: number) {
    return `Hi ${name}, ${age} tahun`;
}
greet("Yunus", 25);   // positional
```

```swift
// Swift — external label (person, withAge) berbeda dari internal (name, age)
func greet(person name: String, withAge age: Int) -> String {
    return "Hi \(name), \(age) tahun"
}
greet(person: "Yunus", withAge: 25)   // caller pakai LABEL

// Tanpa label eksternal = pakai nama internal sebagai label
func greet(_ name: String) { ... }    // underscore = tanpa label
greet("Yunus")

// Default value
func greet(_ name: String = "Anon") { ... }
```

Ini kenapa kamu sering lihat kode seperti `NavigationLink(value: item)`, `Button("Tambah") { }` — label eksternal itu bagian dari "API" function.

---

### 4. Enum Associated Values — lebih powerful dari TS union

TypeScript pakai discriminated union (struktur yang beda per kasus). Swift punya ini **bawaan enum** — lebih compact dan type-safe.

```typescript
// TypeScript — discriminated union
type Result =
  | { status: 'success'; data: Item }
  | { status: 'error'; message: string };

function handle(r: Result) {
  if (r.status === 'success') {
    // r.data tersedia (narrowed)
  } else {
    // r.message tersedia
  }
}
```

```swift
// Swift — enum dengan associated values
enum Result {
    case success(Item)          // bawa data
    case failure(String)        // bawa data lain
    case loading                 // tanpa data
}

func handle(_ result: Result) {
    switch result {
    case .success(let item):
        print(item)              // pattern matching = narrowing otomatis
    case .failure(let message):
        print(message)
    case .loading:
        break
    }
}
```

**Referensi project:** `Models/Step.swift` yang kamu buat — enum route untuk programmatic nav.

---

### 5. Error Handling — wajib di Swift, opsional di TypeScript

**Perbedaan inti:** Function TypeScript yang `throw` boleh diabaikan caller-nya (tidak error compile). Function Swift yang `throws` **WAJIB** ditangani — kompiler menolak kalau tidak.

```typescript
// TypeScript — boleh tidak di-handle
function risky(): Promise<string> {
  throw new Error('boom');
}
async function main() {
  const x = risky();   // ❌ ini bahkan salah (butuh await), tapi TIDAK compile error
  // promise rejection diabaikan → unhandled rejection
}
```

```swift
// Swift — kompiler memaksa
func risky() throws -> String {
    throw SomeError.boom
}
func main() {
    // let x = try risky()      // ❌ COMPILE ERROR: bukan di dalam do/catch
    do {
        let x = try risky()     // ✅
    } catch {
        print("Error: \(error)")
    }
}
```

**3 bentuk `try`:**

| Sintaks | Perilaku | Kapan Pakai |
|---|---|---|
| `try` | Throws error, wajib di `do/catch` | Normal |
| `try?` | Ubah jadi Optional (nil kalau error) | Tidak peduli error, cukup "ada/tidak" |
| `try!` | Force — crash kalau error | 100% yakin tidak akan gagal |

```swift
// try? — mirip .catch → null di JS
let data = try? risky()       // String? (nil kalau gagal)

// try! — mirip non-null assertion
let data = try! risky()       // String (crash kalau gagal)
```

**Referensi project:** `Services/StorageService.swift` kamu — sudah memakai `do/catch` + `try`.

---

### 6. Closures — beberapa detail yang tidak ada di TS

Closure = arrow function. Konsep sama, tapi ada 2 hal baru:

**a) `@escaping` — tidak ada di TS**

Di TypeScript, semua arrow function bisa disimpan dan dipanggil nanti (escaping). Di Swift, **default closure itu non-escaping** — closure tidak boleh disimpan/dipanggil setelah function selesai. Kalau dipakai untuk callback async (simpan lalu panggil nanti), harus tandai `@escaping`.

```typescript
// TypeScript — selalu "escaping", tidak perlu tanda apa-apa
function fetchData(cb: (data: string) => void) {
  setTimeout(() => cb("done"), 1000);   // ✅ disimpan, dipanggil nanti
}
```

```swift
// Swift — wajib @escaping untuk callback async
func fetchData(_ completion: @escaping (String) -> Void) {
    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
        completion("done")   // dipanggil NANTI → butuh @escaping
    }
}
```

**b) Capture list `[weak self]` — tidak ada di TS**

Swift punya ARC (Automatic Reference Counting) — pengelolaan memori manual-ish. Closure yang menangkap `self` bisa menyebabkan **retain cycle** (memory leak). Solusi: `[weak self]`.

```swift
class MyClass {
    func run() {
        fetchData { [weak self] result in   // weak = jangan pegang kuat self
            self?.handle(result)             // self sekarang optional
        }
    }
}
```

Di TypeScript kamu tidak pernah memikirkan ini — GC menangani semuanya.

**c) Trailing closure syntax**

```swift
// Tanpa trailing closure
List(items, rowContent: { item in Text(item) })

// Dengan trailing closure (idiomatic) — closure terakhir pindah ke luar
List(items) { item in
    Text(item)
}

// $0 = shorthand untuk parameter pertama (seperti `_` di TS?)
items.map { $0 * 2 }
```

---

### 7. String Indexing — GOTCHA terbesar untuk orang TS

Di TypeScript, string bisa di-index dengan angka integer: `str[0]`, `str.slice(0, 3)`. **Di Swift, string TIDAK bisa di-index dengan Int.**

```typescript
// TypeScript
const s = "Hello";
console.log(s[0]);       // "H"
console.log(s.slice(0, 3)); // "Hel"
```

```swift
// Swift
let s = "Hello"
print(s[0])               // ❌ COMPILE ERROR: String tidak di-index dengan Int
print(s[s.startIndex])    // ✅ "H"
print(s[s.index(s.startIndex, offsetBy: 3)])  // ✅ "l"
```

**Kenapa?** Swift `String` menyimpan Unicode (karakter bisa multi-byte: emoji, aksara kompleks). Index integer tidak aman karena "karakter" tidak selalu 1 byte. Swift memaksa kamu lewat `String.Index`.

**Praktik yang disarankan (hindari manual indexing):**

```swift
let s = "Hello"
s.first                     // Optional<Character> = "H"
s.hasPrefix("He")           // true
s.hasSuffix("lo")           // true
s.contains("ell")           // true
s.lowercased()              // "hello"
s.uppercased()              // "HELLO"
s.split(separator: " ")     // array
s.map { $0 }                // iterasi karakter
```

**Catatan:** `[Character]` (array karakter) bisa di-index dengan Int — kalau perlu index, konversi dulu:

```swift
let chars = Array(s)   // [Character]
print(chars[0])        // "H" ✅
```

---

### 8. switch Pattern Matching — lebih powerful dari TS

**a) Tidak perlu `break`** — Swift switch tidak fall-through (tidak mengeksekusi case berikutnya).

**b) Pattern matching — bukan cuma compare nilai:**

```swift
let x = 25

switch x {
case 0: print("nol")
case 1...10: print("kecil")            // RANGE matching
case let n where n % 2 == 0:           // WHERE clause
    print("genap: \(n)")
default: print("lainnya")
}

// Tuple pattern
let point = (x: 3, y: 4)
switch point {
case (0, 0): print("origin")
case (let x, 0): print("di sumbu X: \(x)")
case (0, let y): print("di sumbu Y: \(y)")
default: print("bebas")
}
```

**c) `if case` — match satu case tanpa switch:**

```swift
enum Result { case success(Int), failure(String) }

let r = Result.success(10)
if case .success(let value) = r {
    print("Berhasil: \(value)")
}
```

**Analog TS:** `switch` + type narrowing manual (`if (typeof x === ...)`) diganti dengan pattern matching otomatis.

---

### 9. Protocol vs Interface — mirip, tapi ada perbedaan

Dasar sama: `protocol` = kontrak yang harus dipenuhi. Tapi ada tambahan:

**a) `associatedtype` — tidak ada di TS interface**

```swift
protocol Container {
    associatedtype Item          // generic "placeholder" di dalam protocol
    var count: Int { get }
    mutating func add(_ item: Item)
}

struct IntBox: Container {
    typealias Item = Int          // tentukan tipe konkret
    var count: Int { items.count }
    var items: [Int] = []
    mutating func add(_ item: Int) { items.append(item) }
}
```

**b) Constraint lebih ekspresif:**

```typescript
// TypeScript
function save<T extends Serializable>(value: T) { }
```

```swift
// Swift — beberapa cara constraint
func save<T: Codable>(_ value: T) { }                    // conform 1 protocol
func process<T: Codable & Hashable>(_ v: T) { }          // 2 protocol sekaligus
func debug<T>(_ value: T) where T: Comparable { }        // where clause
```

**c) Retroactive conformance:** bisa membuat tipe yang *sudah ada* conform ke protocol baru lewat `extension` — tidak bisa di TS.

```swift
extension String: Displayable {   // menambah conformance ke tipe existing
    func display() -> String { self }
}
```

**Referensi project:** `UserProfile: Codable`, `Item: Identifiable, Hashable` — kamu sudah pakai.

---

### 10. Type Casting — beda dari TS

| TS | Swift | Perilaku |
|---|---|---|
| `value as Type` | `value as Type` | Upcasting (aman) |
| `value as Type` | `value as? Type` | **Safe downcast** — return `Optional` (nil kalau gagal) |
| `value as Type` (paksa) | `value as! Type` | **Force** — crash kalau gagal |
| — | `value as! Type` | Jarang dipakai, hindari |

```typescript
// TypeScript — "as" bisa gagal secara runtime tanpa warning
const num = someUnknown as number;
```

```swift
// Swift — as? aman, as! berbahaya
let maybe = someUnknown as? String   // String? (nil kalau bukan String)
let sure  = someUnknown as! String   // crash kalau bukan String
```

---

### 11. Access Control — ada level ekstra

| TS | Swift | Scope |
|---|---|---|
| `private` | `private` | Scope deklarasi (struct/class/extension) |
| — | `fileprivate` | **1 file** (tidak ada di TS) |
| `public` | `internal` | Module (default — semua yang tidak ditandai) |
| `public` | `public` | Di luar module |

---

### 12. Property Observers — tidak ada di TS

`didSet`/`willSet` — hook yang otomatis dipanggil saat property berubah. Di TS, kamu harus manual (getter/setter atau fungsi setter).

```swift
var name: String = "" {
    willSet {
        print("Akan berubah ke \(newValue)")   // sebelum assign
    }
    didSet {
        print("Berubah dari \(oldValue) ke \(name)")  // setelah assign
        validate()   // trigger validasi otomatis
    }
}

name = "Yunus"
// Output: "Akan berubah ke Yunus"
// Output: "Berubah dari  ke Yunus"
```

**Analog TS:** getter/setter pattern, tapi lebih ketat & otomatis. Jangan tertukar dengan `useEffect` — ini per-property, bukan per-render.

---

### 13. `guard` — pattern early return

Tidak ada `guard` di TS. Ini pattern idiomatic Swift untuk "keluar function lebih awal kalau kondisi tidak terpenuhi".

```typescript
// TypeScript
function load(): User | null {
  const data = getData();
  if (data === null) return null;   // early return
  const parsed = parse(data);
  if (parsed === null) return null;
  return parsed;
}
```

```swift
// Swift — guard menyingkat & membawa value ke scope luar
func load() -> User? {
    guard let data = getData() else { return nil }
    guard let parsed = parse(data) else { return nil }
    return parsed      // data & parsed TERSEDIA di sini
}
```

**Kenapa `guard` lebih baik dari `if`:** 
- Value hasil unwrap **tersedia setelah guard** (bukan terkurung dalam block)
- Semakin banyak early-exit, makin jelas alurnya (baca dari atas ke bawah)
- `if let` mengurung value dalam scope — kalau perlu dipakai di luar, pakai `guard`

---

### 14. `self` vs `this` vs `Self`

| Sintaks | Arti | Analog TS |
|---|---|---|
| `self` | instance yang sedang jalan | `this` |
| `Self` (kapital) | **tipe** dari instance | `this.constructor` / metatype |
| `SomeType.self` | referensi ke tipe | `typeof SomeType` |

```swift
self.name          // this.name
Self.someStatic    // Tipe.staticProp
UserProfile.self   // metatype — dipakai di JSONDecoder.decode(UserProfile.self, ...)
```

**Kenapa kamu lihat `UserProfile.self`:** function generic `load<T>(_ type: T.Type)` butuh metatype — `UserProfile.self` adalah nilai yang mewakili tipe `UserProfile`.

---

### 15. Inout Parameters — pass by reference

Di TS, object selalu pass by reference (mutable). Primitive pass by value. Di Swift, **semua parameter default pass by value (copy)** — bahkan untuk class reference juga lewat referensi yang disalin. Untuk mengubah nilai asli dari dalam function, pakai `inout`.

```swift
func increment(_ number: inout Int) {   // inout = bisa ubah nilai asli
    number += 1
}

var score = 5
increment(&score)                        // & = kirim address
print(score)                             // 6
```

**Analog TS:** mutasi `let` primitive di dalam function TIDAK berpengaruh ke luar — Swift `inout` memberikannya "seperti" reference untuk value type.

---

## Bagian C — Glosarium Cepat TS → Swift

| TypeScript | Swift | Keterangan |
|---|---|---|
| `const x` | `let x` | Immutable |
| `let x` | `var x` | Mutable |
| `x: string` | `x: String` | Annotation (Swift kapital) |
| `T \| null` | `T?` | Optional |
| `x ?? default` | `x ?? default` | Coalescing (sama) |
| `x!.prop` (non-null!) | `x!.prop` | Force unwrap |
| `this` | `self` | Instance |
| `this.constructor` | `Self` | Metatype |
| `typeof X` | `X.self` | Metatype value |
| `interface` | `protocol` | Kontrak |
| `implements` | `: Protocol` | Conform |
| `extends` (class) | `: Class` | Inherit |
| `constructor()` | `init()` | Constructor |
| `super()` | `super.init()` | Parent constructor |
| `try/catch` | `do/catch` | Error handling |
| `throw` | `throw` | Sama |
| `as Type` | `as? Type` | Safe cast |
| `as Type` (paksa) | `as! Type` | Force cast |
| `arr.find()` | `arr.first(where:)` | Find |
| `arr.filter()` | `arr.filter {}` | Sama |
| `arr.includes()` | `arr.contains()` | Sama |
| `for (const x of arr)` | `for x in arr` | Iterasi |
| `${x}` template | `\(x)` | Interpolation |
| `obj.prop = v` | `obj.prop = v` (class) | Mutasi |
| `{x}.prop = v` (object) | Struct: wajib `mutating` | Value type |
| `function f(x) {}` | `func f(_ x: Int) {}` | Function |
| `(x) => x * 2` | `{ $0 * 2 }` | Closure |

---

## Rekomendasi Cara Belajar

1. **Baca Bagian A sekali saja** — konfirmasi "ini yang sudah aku tahu", lanjut.
2. **Fokus Bagian B nomor 1, 2, 5, 6** — paling sering muncul di coding SwiftUI sehari-hari.
3. **Nomor 7 (String indexing)** — baca & ingat, kena sekali langsung sadar.
4. Buka file-file project kamu dan **temukan contoh setiap konsep Bagian B** — misal `guard` di StorageService, `enum` di Step, `Codable` di UserProfile.
5. Setelah ini, lanjut ke modul **Networking** — semua konsep di sini (Optional, do/catch, closures, async) jadi bekal utama.
