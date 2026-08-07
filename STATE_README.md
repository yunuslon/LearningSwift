# State Management — SwiftUI untuk Developer React Native

Dokumentasi lengkap state management di SwiftUI, dengan analogi React Native di setiap konsep.

## Prasyarat

- iOS 17+ (menggunakan `@Observable` macro — pattern modern)
- Sudah paham `useState`, `useContext`, Zustand/Redux di React Native

## Konsep Utama

Di React Native, state management berjenjang:
1. `useState` → state lokal
2. Props + callback → share state ke child
3. Context / Zustand / Redux → state global

Di SwiftUI **sama persis**, hanya beda nama:
1. `@State` → state lokal
2. `@Binding` → share state ke child (dua arah)
3. `@Observable` + `@Environment` → state global

## Peta File

```
Models/
├── CounterStore.swift             // @Observable store sederhana (analog Zustand store)
└── CartStore.swift                // @Observable store array + computed (analog Context store)

Views/StateDemo/
├── StateDemoNavigation.swift      // Entry point tab — menu list ke semua demo
├── LocalStateView.swift           // Demo @State (analog useState)
├── BindingDemoView.swift          // Demo @Binding (analog lift state up / prop callback)
├── ObservableStoreView.swift      // Demo @Observable + @Bindable (analog Zustand)
└── EnvironmentDemoView.swift      // Demo @Environment (analog React Context)
```

## Detail Setiap Pattern

---

### 1. @State — analog `useState`

**File:** `Views/StateDemo/LocalStateView.swift`

**Kapan pakai:** State sederhana yang hanya dibutuhkan oleh satu view.

| React Native | SwiftUI |
|---|---|
| `const [count, setCount] = useState(0)` | `@State private var count = 0` |
| `const [text, setText] = useState("")` | `@State private var text = ""` |
| `const [isOn, setIsOn] = useState(false)` | `@State private var isOn = false` |
| `setCount(count + 1)` | `count += 1` (mutasi langsung) |
| `setCount(prev => prev + 1)` | `count += 1` (sama, tidak perlu prev) |

**Perbedaan penting:**
- Di RN: `setX(newValue)` → trigger re-render
- Di SwiftUI: langsung mutasi `x = newValue` → SwiftUI otomatis detect & re-render
- `private` = best practice, artinya hanya view ini yang boleh ubah

**Dollar sign ($):**
- `$count` = Binding (dua arah) — dipakai oleh UI control yang perlu TULIS (Toggle, TextField, Stepper)
- `count` = nilai saja (baca) — dipakai oleh Text, kondisional, dll

**Contoh pemakaian $:**
```swift
Toggle("Dark Mode", isOn: $isOn)       // $isOn = Toggle bisa baca DAN tulis
TextField("Nama", text: $text)          // $text = TextField bisa baca DAN tulis
Text("Count: \(count)")                 // count tanpa $ = hanya baca nilai
```

---

### 2. @Binding — analog lift state up / prop callback

**File:** `Views/StateDemo/BindingDemoView.swift`

**Kapan pakai:** Child view perlu mengubah state yang dimiliki parent.

| React Native | SwiftUI |
|---|---|
| `<Child value={name} onChange={setName} />` | `ChildView(name: $name)` |
| `props.value` (baca) | `name` (baca) |
| `props.onChange(newVal)` (tulis) | `name = newVal` (tulis langsung) |

**Konsep:**
- Parent punya `@State` → ia adalah **pemilik** state
- Child punya `@Binding` → ia adalah **peminjam** state
- Perubahan di child otomatis terlihat di parent (dan sebaliknya)

**Di RN kamu perlu 2 props (value + onChange). Di SwiftUI cukup 1: `@Binding`.**

**Cara kirim binding dari parent:**
```swift
// Parent
@State private var name = ""
ChildView(name: $name)    // $ = kirim binding, bukan nilai

// Child
@Binding var name: String  // terima binding, bisa baca & tulis
```

**Aturan:**
- `@Binding` TIDAK punya nilai default — parent yang wajib kasih
- Jangan pakai `@State` di child kalau data berasal dari parent
- `@Binding` bukan state — ia hanya "pointer" ke state milik parent

---

### 3. @Observable Store — analog Zustand store

**File:** `Models/CounterStore.swift`, `Views/StateDemo/ObservableStoreView.swift`

**Kapan pakai:** Logic state kompleks, banyak method, atau state yang akan di-share.

| React Native (Zustand) | SwiftUI |
|---|---|
| `create((set) => ({ count: 0 }))` | `@Observable class CounterStore { var count = 0 }` |
| `increment: () => set(s => ({ count: s.count + 1 }))` | `func increment() { count += 1 }` |
| `const { count } = useCounterStore()` | `@State var store = CounterStore()` → `store.count` |
| `const increment = useCounterStore(s => s.increment)` | `store.increment()` |

**Definisi store:**
```swift
@Observable
class CounterStore {
    var count = 0                    // state (otomatis tracked)
    
    func increment() { count += 1 } // action
    func decrement() { count = max(0, count - 1) }
    func reset() { count = 0 }
}
```

**Pemakaian di view (owned):**
```swift
struct MyView: View {
    @State private var store = CounterStore()  // view MEMILIKI store
    
    var body: some View {
        Text("\(store.count)")
        Button("+") { store.increment() }
    }
}
```

**Kenapa `@Observable` lebih baik dari `ObservableObject` (pattern lama)?**

| `ObservableObject` (iOS 13-16) | `@Observable` (iOS 17+) |
|---|---|
| Harus conform protocol | Cukup tambah macro |
| Harus `@Published var` per property | Semua property otomatis tracked |
| Re-render SEMUA view yang observe | Re-render HANYA view yang BACA property yang berubah |
| `@StateObject` / `@ObservedObject` | Cukup `@State` |

---

### 4. @Bindable — two-way binding ke property store

**File:** `Views/StateDemo/ObservableStoreView.swift`

**Kapan pakai:** UI control (Stepper, Slider, TextField) perlu langsung tulis ke property `@Observable` store.

**Masalah:** `$store.count` tidak bisa langsung jadi `Binding<Int>` — perlu dibungkus dulu.

**Solusi:**
```swift
let bindable = Bindable(store)
Stepper("Count: \(store.count)", value: bindable.count, in: 0...100)
//                                       ^^^^^^^^^^^^^^^ = Binding<Int>
```

**Analog RN:** Tidak ada padanan langsung. Paling mirip dengan controlled component yang langsung tulis ke store ref.

---

### 5. @Environment — analog React Context

**File:** `Models/CartStore.swift`, `Views/StateDemo/EnvironmentDemoView.swift`

**Kapan pakai:** Store perlu diakses banyak view tanpa prop drilling.

| React Native | SwiftUI |
|---|---|
| `createContext()` | Tidak perlu — cukup class `@Observable` |
| `<Context.Provider value={store}>` | `.environment(store)` |
| `useContext(MyContext)` | `@Environment(CartStore.self) var cart` |
| Context consumer auto re-render | Sama — auto re-render |

**Alur lengkap:**

```swift
// 1. DEFINISI store (file terpisah)
@Observable
class CartStore {
    var items: [String] = []
    var count: Int { items.count }     // computed = selector
    func add(item: String) { items.append(item) }
    func remove(item: String) { ... }
}

// 2. INJECT di parent (biasanya di root/tab level)
struct ParentView: View {
    @State private var cart = CartStore()
    
    var body: some View {
        ChildA()
        ChildB()
            .environment(cart)          // inject ke SEMUA descendant
    }
}

// 3. KONSUMSI di child manapun (tanpa props!)
struct ChildA: View {
    @Environment(CartStore.self) var cart   // ambil dari environment
    
    var body: some View {
        Text("Items: \(cart.count)")        // baca
        Button("Add") { cart.add(item: "X") } // tulis
    }
}
```

**Aturan penting:**
- `.environment(store)` harus dipanggil DI ATAS view yang membutuhkan
- Kalau child pakai `@Environment(CartStore.self)` tapi parent tidak inject → **app crash**
- Di `#Preview` juga harus inject `.environment(CartStore())`

**Computed property = selector:**
```swift
var count: Int { items.count }  // otomatis update saat items berubah
// ~ Analog: useMemo(() => items.length, [items])
// ~ Atau selector Zustand: (s) => s.items.length
```

---

## Diagram Alur Keputusan

```
Butuh state? 
│
├─ Hanya di 1 view? → @State
│
├─ Child perlu ubah state parent? → @Binding
│
├─ Logic kompleks / banyak method?
│   ├─ Hanya 1 view tree pakai? → @State var store = MyStore()
│   └─ Banyak view perlu akses? → .environment(store) + @Environment
│
└─ UI control perlu tulis ke store? → @Bindable
```

## Perbandingan Lengkap: React Native ↔ SwiftUI

| Konsep | React Native | SwiftUI (iOS 17+) |
|---|---|---|
| State lokal | `useState(initialValue)` | `@State private var x = initialValue` |
| Update state | `setX(newValue)` | `x = newValue` |
| State sebelumnya | `setX(prev => prev + 1)` | `x += 1` (langsung) |
| Kirim ke child (read-only) | `<Child data={x} />` | `ChildView(data: x)` — pakai `let` |
| Kirim ke child (read+write) | `<Child value={x} onChange={setX} />` | `ChildView(value: $x)` — pakai `@Binding` |
| Store/reducer | `useReducer` / Zustand `create()` | `@Observable class MyStore {}` |
| Pakai store (lokal) | `const store = useMyStore()` | `@State var store = MyStore()` |
| Context provider | `<Ctx.Provider value={store}>` | `.environment(store)` |
| Context consumer | `useContext(Ctx)` | `@Environment(MyStore.self) var store` |
| Computed/derived | `useMemo(() => fn, [deps])` | `var computed: T { expression }` |
| Effect on mount | `useEffect(() => {}, [])` | `.onAppear { }` atau `.task { }` |
| Effect on change | `useEffect(() => {}, [dep])` | `.onChange(of: dep) { }` |
| Ref (no re-render) | `useRef(value)` | `let` biasa atau `@State` tanpa binding di body |

## Urutan Belajar yang Disarankan

1. **LocalStateView.swift** — mulai dari sini, paling familiar (useState)
2. **BindingDemoView.swift** — pahami $ dan aliran data parent↔child
3. **CounterStore.swift** → **ObservableStoreView.swift** — store external
4. **CartStore.swift** → **EnvironmentDemoView.swift** — store global (Context)

## Tips & Gotchas

1. **Jangan pakai @State di child untuk data dari parent** — gunakan `let` (read-only) atau `@Binding` (read+write)
2. **@State untuk class harus `@Observable`** — kalau class biasa, SwiftUI tidak bisa detect perubahan
3. **Computed property di @Observable = gratis** — tidak perlu `useMemo`, SwiftUI otomatis track dependency
4. **`@Environment` crash kalau lupa inject** — selalu pastikan `.environment(store)` ada di atas
5. **Pattern lama masih banyak di tutorial** — kalau lihat `@StateObject`/`@ObservedObject`/`@Published`, itu iOS 13-16 style, di iOS 17+ pakai `@Observable`/`@State`/`@Environment`
