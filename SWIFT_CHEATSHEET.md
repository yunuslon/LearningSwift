# Swift Cheatsheet — untuk Developer TypeScript

Ringkasan 1 halaman dasar Swift. Detail lengkap: lihat [SWIFT_BASICS.md](./SWIFT_BASICS.md).

## Yang SAMA (sudah tahu dari TS — tidak perlu detail)

| TypeScript | Swift |
|---|---|
| `x ?? default` | `x ?? default` |
| `x?.y` | `x?.y` |
| `map`, `filter`, `reduce` | `map`, `filter`, `reduce` |
| `cond ? a : b` | `cond ? a : b` |
| `` `${x}` `` | `"\(x)"` |
| `try { } catch { }` | `do { } catch { }` |
| `<T extends X>` | `<T: X>` |
| `interface` / `implements` | `protocol` / `: Protocol` |
| `async`/`await` | `async`/`await` |

## Yang BEDA (yang bikin salah paham)

### Optional — lebih ketat dari `T | null`

```swift
var name: String? = getUserName()

if let x = name { use(x) }        // scope lokal
guard let x = name else { return } // value keluar scope, early return
let y = name ?? "default"          // coalescing
let z = name!                       // force (hindari!)
```

### Struct = Value Type (copy) vs Class = Reference

```swift
struct P { var x = 1 }
var a = P(); var b = a      // b = COPY
a.x = 2                     // b.x tetap 1

class C { var x = 1 }
let a = C(); let b = a      // b = SHARE
a.x = 2                     // b.x = 2 juga

struct S {
    var v = 0
    mutating func inc() { v += 1 }   // wajib mutating
}
```

### Parameter Labels

```swift
func greet(person name: String) { }   // caller pakai `person`, body pakai `name`
greet(person: "Yunus")
func greet(_ name: String) { }        // `_` = tanpa label
greet("Yunus")
```

### Error — WAJIB di-handle

```swift
func risky() throws -> String { ... }
do { let x = try risky() } catch { print(error) }
let x = try? risky()     // String? (nil kalau error)
let x = try! risky()     // crash kalau error
```

### Closures

```swift
items.map { $0 * 2 }                  // trailing closure, $0 = param 1
func fetch(_ cb: @escaping (String) -> Void) { }   // @escaping utk callback async
fetch { [weak self] result in }       // [weak self] cegah retain cycle
```

### String Indexing — TIDAK bisa pakai Int

```swift
let s = "Hello"
s[0]                        // ❌ compile error
Array(s)[0]                 // ✅ "H"
s.first, s.hasPrefix("He")  // pakai API string
```

### switch = Pattern Matching (tanpa break)

```swift
switch x {
case 0: print("nol")
case 1...10: print("range")
case let n where n % 2 == 0: print("genap")
default: break
}
```

### Casting

```swift
value as? String   // safe → String?
value as! String   // force → crash kalau salah
```

### Property Observers

```swift
var name: String = "" {
    willSet { print(newValue) }   // sebelum
    didSet  { print(oldValue) }   // setelah
}
```

### guard — early return idiomatic

```swift
guard let data = getData() else { return nil }
// data tersedia di sini
```

## Glosarium Cepat

| TS | Swift |
|---|---|
| `const` / `let` | `let` / `var` |
| `string` / `number` | `String` / `Int`, `Double` |
| `this` | `self` |
| `this.constructor` | `Self` |
| `typeof X` | `X.self` |
| `constructor()` | `init()` |
| `arr.find(x => ...)` | `arr.first(where: { ... })` |
| `arr.includes(x)` | `arr.contains(x)` |
| `for (const x of arr)` | `for x in arr` |
| `as Type` | `as? Type` |

## Aturan Mental

1. **Optional tidak bisa dipakai sebelum di-unwrap** — kompiler memaksa
2. **Struct di-copy, class di-share** — pikirkan saat assign/mutasi
3. **`guard let` untuk early return**, `if let` untuk scope lokal
4. **Function `throws` wajib `do/catch`** (atau `try?`/`try!`)
5. **String jangan di-index dengan Int** — pakai `Array(s)` atau API string
6. **Semua SwiftUI View adalah struct** — value type
7. **`self`/`Self`/`X.self`** — instance / tipe-instance / metatype
