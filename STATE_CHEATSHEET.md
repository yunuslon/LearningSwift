# State Management Cheatsheet — SwiftUI untuk Developer React Native

Ringkasan satu-halaman state management. Detail lengkap: lihat [STATE_README.md](./STATE_README.md).

## Tabel Mapping Cepat

| React Native | SwiftUI | Simbol |
|---|---|---|
| `useState(0)` | `@State private var x = 0` | |
| `setX(newVal)` | `x = newVal` | |
| `value + onChange` prop | `@Binding var x: Type` | |
| Kirim binding ke child | `ChildView(x: $x)` | `$` = binding |
| Zustand store | `@Observable class Store {}` | |
| `useStore()` (lokal) | `@State var store = Store()` | |
| Context.Provider | `.environment(store)` | |
| useContext | `@Environment(Store.self) var store` | |
| useMemo/selector | `var x: T { computed }` | |
| useEffect(,[]) | `.onAppear {}` / `.task {}` | |
| useEffect(,[dep]) | `.onChange(of: dep) {}` | |

## @State (useState)

```swift
@State private var count = 0        // deklarasi
count += 1                           // mutasi → auto re-render
Text("\(count)")                     // baca nilai
Toggle("On", isOn: $isOn)           // $ = binding dua arah
TextField("...", text: $text)        // $ = binding dua arah
```

## @Binding (lift state up)

```swift
// PARENT: pemilik state
@State private var name = ""
ChildView(name: $name)               // kirim binding

// CHILD: peminjam state
@Binding var name: String            // terima binding
TextField("Name", text: $name)       // forward binding ke control
```

## @Observable Store

```swift
// DEFINISI (di Models/)
@Observable
class CounterStore {
    var count = 0                    // tracked otomatis
    var doubled: Int { count * 2 }  // computed
    func increment() { count += 1 } // action
}

// PEMAKAIAN (owned oleh view)
@State private var store = CounterStore()
Text("\(store.count)")
Button("+") { store.increment() }
```

## @Bindable (two-way ke store)

```swift
@State private var store = CounterStore()
let bindable = Bindable(store)
Stepper("Count", value: bindable.count, in: 0...100)
```

## @Environment (Context)

```swift
// INJECT (di parent/root)
@State private var cart = CartStore()
ChildView()
    .environment(cart)

// KONSUMSI (di child manapun)
@Environment(CartStore.self) var cart
Text("\(cart.count)")
Button("Add") { cart.add(item: "X") }
```

## Kapan Pakai Apa

| Situasi | Gunakan |
|---|---|
| State primitif 1 view | `@State` |
| Child ubah state parent | `@Binding` |
| Store lokal (1 view tree) | `@State var store = Store()` |
| Store global (banyak view) | `.environment()` + `@Environment` |
| UI control tulis ke store | `@Bindable` |

## Dollar Sign ($) Cheatsheet

| Syntax | Artinya |
|---|---|
| `$count` | `Binding<Int>` dari `@State var count` |
| `$store.name` | Error! Tidak bisa langsung dari @Observable |
| `Bindable(store).name` | `Binding<String>` dari `@Observable` property |
| `$name` di child | Forward `@Binding` ke control berikutnya |

## Pattern Lama vs Baru

| Lama (iOS 13-16) | Baru (iOS 17+) |
|---|---|
| `ObservableObject` | `@Observable` |
| `@Published var` | `var` biasa |
| `@StateObject` | `@State` (class) |
| `@ObservedObject` | Tidak perlu |
| `@EnvironmentObject` | `@Environment(Type.self)` |

## Aturan Penting

1. `@State` = PEMILIK. `@Binding` = PEMINJAM. Jangan tukar.
2. `$` = ambil Binding. Tanpa `$` = ambil nilai.
3. `@Observable`: semua `var` otomatis tracked — tidak perlu `@Published`.
4. `.environment(store)` WAJIB di atas view yang pakai `@Environment` — kalau lupa = crash.
5. Computed property di `@Observable` = otomatis reactive — tidak perlu `useMemo`.
6. Jangan beri nilai default ke `@Binding` — parent yang wajib kasih.
7. SwiftUI hanya re-render view yang MEMBACA property yang berubah (granular).

## Alur Keputusan Cepat

```
State dibutuhkan?
├─ 1 view saja?         → @State
├─ Child perlu ubah?    → @Binding
├─ Logic kompleks?
│  ├─ 1 view tree?     → @State var store = Store()
│  └─ Banyak view?     → .environment() + @Environment
└─ Control tulis store? → @Bindable
```
