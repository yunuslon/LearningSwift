# Layout & Container — SwiftUI untuk Developer React Native (TypeScript)

Dokumentasi lengkap layout di SwiftUI, dengan analogi React Native Flexbox di setiap konsep.

## Prasyarat

- Sudah paham Flexbox di React Native (`flexDirection`, `alignItems`, `justifyContent`, `flex`, `gap`)
- Sudah selesai modul Navigation & State Management

## Perbedaan Fundamental: Flexbox vs SwiftUI Layout

| React Native (Flexbox) | SwiftUI |
|---|---|
| Satu `<View>` + style props | Container terpisah per arah (VStack/HStack/ZStack) |
| `flexDirection: 'column'` (default) | `VStack` (default vertikal) |
| `flexDirection: 'row'` | `HStack` |
| `position: 'absolute'` | `ZStack` / `.overlay` / `.background` |
| Semua di 1 style object | Modifier chain per view |
| Box model (margin + padding + border) | Hanya padding (TIDAK ada margin) |

**Mental model:**
- RN: "Atur style di setiap View"
- SwiftUI: "Pilih container yang tepat, lalu modifikasi child"

---

## Peta File

```
Views/LayoutDemo/
├── LayoutDemoNavigation.swift     // Tab entry + NavigationStack + menu
├── StacksView.swift               // VStack + HStack + ZStack + alignment + spacing
├── FrameSizing.swift              // frame + Spacer + padding + fixedSize
├── GridView.swift                 // LazyVGrid + GridItem (flexible/fixed/adaptive)
├── GeometryView.swift             // GeometryReader + SafeAreaInsets
├── ScrollLayoutView.swift         // ScrollView + LazyVStack + LazyHStack
└── OverlayBackgroundView.swift    // .overlay + .background + ZStack comparison
```

---

## 1. VStack / HStack / ZStack — Container Utama

### VStack = `flexDirection: 'column'`

Susun child **vertikal** (atas ke bawah).

```swift
VStack(alignment: .leading, spacing: 12) {
    Text("Item 1")
    Text("Item 2")
    Text("Item 3")
}
```

| Parameter | Analog RN | Nilai |
|---|---|---|
| `alignment` | `alignItems` | `.leading` / `.center` / `.trailing` |
| `spacing` | `gap` | angka (pt) |

| RN `alignItems` | SwiftUI VStack `alignment` |
|---|---|
| `'flex-start'` | `.leading` |
| `'center'` | `.center` |
| `'flex-end'` | `.trailing` |

### HStack = `flexDirection: 'row'`

Susun child **horizontal** (kiri ke kanan).

```swift
HStack(alignment: .center, spacing: 8) {
    Text("Left")
    Text("Right")
}
```

| RN `alignItems` (cross axis) | SwiftUI HStack `alignment` |
|---|---|
| `'flex-start'` | `.top` |
| `'center'` | `.center` |
| `'flex-end'` | `.bottom` |

### ZStack = overlap / `position: 'absolute'`

Menumpuk child di posisi yang sama — layer dari belakang ke depan.

```swift
ZStack(alignment: .bottomTrailing) {
    Image("background")    // layer belakang
    Text("overlay")        // layer depan
}
```

| ZStack alignment | Posisi anchor |
|---|---|
| `.topLeading` | Kiri atas |
| `.center` | Tengah (default) |
| `.bottomTrailing` | Kanan bawah |

---

## 2. Frame & Sizing — Kontrol Ukuran

### frame fixed = `width` + `height`

```swift
Text("Box")
    .frame(width: 200, height: 50)
// ~ style={{ width: 200, height: 50 }}
```

### frame max = `flex: 1` / `width: '100%'`

```swift
Text("Full width")
    .frame(maxWidth: .infinity)
// ~ style={{ flex: 1 }} atau style={{ width: '100%' }}

Text("Full + left aligned")
    .frame(maxWidth: .infinity, alignment: .leading)
// ~ style={{ flex: 1, alignSelf: 'flex-start' }}
```

### Spacer = `flex: 1` di dalam stack

```swift
// space-between
HStack {
    Text("Left")
    Spacer()          // isi semua ruang di tengah
    Text("Right")
}
// ~ justifyContent: 'space-between'

// space-evenly
HStack {
    Spacer()
    Text("A")
    Spacer()
    Text("B")
    Spacer()
}
```

| React Native | SwiftUI |
|---|---|
| `justifyContent: 'space-between'` | `HStack { A; Spacer(); B }` |
| `justifyContent: 'space-evenly'` | `HStack { Spacer(); A; Spacer(); B; Spacer() }` |
| `justifyContent: 'center'` | `HStack { Spacer(); A; Spacer() }` |
| `<View style={{ flex: 1 }} />` | `Spacer()` |

### padding — TIDAK ada margin di SwiftUI

```swift
Text("Hello")
    .padding(16)                // semua sisi = padding: 16
    .padding(.horizontal, 16)  // kiri kanan = paddingHorizontal: 16
    .padding(.vertical, 8)     // atas bawah = paddingVertical: 8
    .padding(.leading, 32)     // kiri saja = paddingLeft: 32 (LTR)
    .padding()                 // default sistem (~16)
```

| RN | SwiftUI |
|---|---|
| `padding: 16` | `.padding(16)` |
| `paddingHorizontal: 16` | `.padding(.horizontal, 16)` |
| `paddingVertical: 8` | `.padding(.vertical, 8)` |
| `paddingLeft: 32` | `.padding(.leading, 32)` |
| `margin: 16` | **TIDAK ADA** — pakai padding di parent / Spacer |

**Kenapa tidak ada margin?** SwiftUI layout berbeda dari CSS box model. Jarak antar view diatur oleh `spacing` di parent Stack, bukan oleh view itu sendiri.

---

## 3. LazyVGrid — Multi-Column Layout

### Analog `FlatList numColumns`

```swift
// 3 kolom sama rata
LazyVGrid(
    columns: Array(repeating: GridItem(.flexible()), count: 3),
    spacing: 8
) {
    ForEach(items) { item in
        ItemCell(item: item)
    }
}
// ~ <FlatList numColumns={3} data={items} renderItem={...} />
```

### GridItem — tipe kolom

| Tipe | Perilaku | Analog |
|---|---|---|
| `.flexible()` | Kolom sama rata (isi ruang) | `numColumns` di FlatList |
| `.fixed(80)` | Kolom lebar pasti 80pt | kolom fixed manual |
| `.adaptive(minimum: 80)` | Auto-fit (sebanyak mungkin, min 80pt) | CSS `grid-template-columns: repeat(auto-fill, minmax(80px, 1fr))` |

```swift
// Kolom adaptive — auto-fit berdasarkan min width
LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))]) { ... }
// Putar layar → kolom bertambah otomatis
```

---

## 4. GeometryReader — Ukuran Layar & Safe Area

### Analog `Dimensions.get('window')` + `onLayout`

```swift
GeometryReader { geo in
    let width = geo.size.width       // Dimensions.get('window').width
    let height = geo.size.height     // Dimensions.get('window').height
    let top = geo.safeAreaInsets.top  // useSafeAreaInsets().top
    
    Text("Width: \(Int(width))")
    
    // Responsive sizing
    RoundedRectangle(cornerRadius: 8)
        .frame(width: width * 0.7)   // 70% lebar layar
}
.frame(height: 200)  // WAJIB set frame — tanpa ini expand tak terbatas
```

**PENTING:**
- GeometryReader mengambil SEMUA ruang yang tersedia
- Selalu beri `.frame(height:)` kalau di dalam ScrollView
- Jangan pakai kalau tidak benar-benar butuh ukuran — merusak layout

### Safe Area

| React Native | SwiftUI |
|---|---|
| `<SafeAreaView>` | **Default** — SwiftUI sudah respect safe area |
| `useSafeAreaInsets()` | `geo.safeAreaInsets` |
| Konten masuk ke notch | `.ignoresSafeArea()` |
| Floating bottom bar | `.safeAreaInset(edge: .bottom) { }` |

```swift
// SwiftUI otomatis respect safe area — TIDAK perlu SafeAreaView
// Kalau mau IZINKAN overlap (misal background full screen):
Color.blue
    .ignoresSafeArea()

// Floating footer bar:
List { ... }
    .safeAreaInset(edge: .bottom) {
        Button("Checkout") { }
    }
```

---

## 5. ScrollView + LazyStack — Scrollable Content

| React Native | SwiftUI | Kapan |
|---|---|---|
| `<ScrollView>` | `ScrollView { VStack { } }` | Konten sedikit, tidak lazy |
| `<FlatList>` | `ScrollView { LazyVStack { } }` | Konten banyak, perlu lazy |
| `<FlatList horizontal>` | `ScrollView(.horizontal) { LazyHStack { } }` | Horizontal lazy |
| `List` (SwiftUI) | `List { }` | Data banyak + baked-in swipe/edit |

```swift
// Vertikal lazy scroll (analog FlatList)
ScrollView {
    LazyVStack(spacing: 8) {
        ForEach(items) { item in
            ItemRow(item: item)
        }
    }
}

// Horizontal scroll
ScrollView(.horizontal, showsIndicators: false) {
    LazyHStack(spacing: 12) {
        ForEach(items) { item in
            ItemCard(item: item)
        }
    }
}

// Programmatic scroll (analog scrollToIndex)
ScrollViewReader { proxy in
    ScrollView {
        ForEach(items) { item in
            Text(item.name).id(item.id)
        }
    }
    Button("Scroll to top") {
        proxy.scrollTo(items[0].id, anchor: .top)
    }
}
```

### Kapan pakai apa?

| Kebutuhan | Gunakan |
|---|---|
| < 20 item, simple | `VStack` di dalam `ScrollView` |
| > 20 item, perlu lazy | `LazyVStack` di dalam `ScrollView` |
| List bawaan (separator, swipe) | `List` |
| Grid multi-column | `LazyVGrid` |
| Horizontal carousel | `ScrollView(.horizontal)` + `LazyHStack` |

---

## 6. Overlay & Background — Layering

### 3 cara overlap — kapan pakai mana

| Cara | Ukuran child | Use case |
|---|---|---|
| `.overlay { }` | Ikut ukuran view UTAMA | Badge, caption di atas image |
| `.background { }` | Ikut ukuran view UTAMA | Background color, gradient, border |
| `ZStack { }` | Bebas (masing-masing child) | Layout overlap yang kompleks |

```swift
// .overlay — badge notification
Image(systemName: "bell")
    .overlay(alignment: .topTrailing) {
        Circle().fill(.red).frame(width: 12, height: 12)
    }

// .background — custom background
Text("Hello")
    .padding()
    .background(
        RoundedRectangle(cornerRadius: 8).fill(.blue.opacity(0.1))
    )

// ZStack — multi-layer layout
ZStack {
    Color.blue        // full background
    VStack { ... }    // konten di atas
}
```

### .offset — translate tanpa ubah layout

```swift
Text("Geser")
    .offset(x: 20, y: -10)
// ~ transform: [{ translateX: 20 }, { translateY: -10 }]
// TIDAK mempengaruhi posisi view lain (layout tetap dari posisi asli)
```

---

## Perbandingan Lengkap: React Native ↔ SwiftUI Layout

| React Native | SwiftUI |
|---|---|
| `flexDirection: 'column'` | `VStack` |
| `flexDirection: 'row'` | `HStack` |
| `position: 'absolute'` | `ZStack` / `.overlay` |
| `alignItems: 'flex-start'` | VStack `alignment: .leading` / HStack `alignment: .top` |
| `alignItems: 'center'` | `alignment: .center` |
| `justifyContent: 'space-between'` | `Spacer()` antara children |
| `gap: 12` | `spacing: 12` (di Stack) |
| `flex: 1` | `Spacer()` / `.frame(maxWidth: .infinity)` |
| `width: 200` | `.frame(width: 200)` |
| `width: '100%'` | `.frame(maxWidth: .infinity)` |
| `padding: 16` | `.padding(16)` |
| `margin: 16` | TIDAK ADA (pakai spacing parent) |
| `borderRadius: 8` | `.cornerRadius(8)` / `.clipShape(RoundedRectangle(...))` |
| `backgroundColor: 'blue'` | `.background(Color.blue)` |
| `overflow: 'hidden'` | `.clipped()` |
| `FlatList numColumns={3}` | `LazyVGrid(columns: [...])` |
| `Dimensions.get('window')` | `GeometryReader { geo in geo.size }` |
| `useSafeAreaInsets()` | `geo.safeAreaInsets` |
| `<SafeAreaView>` | Default (sudah respect), `.ignoresSafeArea()` untuk override |
| `<ScrollView>` | `ScrollView { }` |
| `<FlatList>` | `ScrollView { LazyVStack { } }` atau `List` |
| `scrollToIndex` | `ScrollViewReader { proxy in proxy.scrollTo(id) }` |
| `transform: translate` | `.offset(x:y:)` |

## Aturan Layout Penting

1. **Tidak ada margin** — pakai `spacing` di parent Stack atau padding
2. **Urutan modifier PENTING** — `.padding().background()` ≠ `.background().padding()`
3. **GeometryReader greedy** — selalu ambil semua ruang, beri `.frame()` kalau di ScrollView
4. **Safe area default ON** — pakai `.ignoresSafeArea()` untuk override
5. **LazyVStack dalam ScrollView** — untuk list custom yang lazy
6. **List untuk data + interaksi bawaan** — swipe, edit, section headers
7. **Spacer() hanya bekerja di dalam Stack** — di luar Stack tidak efek
8. **`.frame(maxWidth: .infinity)` bukan `flex: 1`** — lebih tepatnya "ambil semua lebar", bukan "bagi rata"
9. **ZStack child pertama = paling belakang** — urutan kode = urutan layer

## Urutan Belajar yang Disarankan

1. `StacksView.swift` — pahami VStack/HStack/ZStack + alignment
2. `FrameSizing.swift` — pahami frame, Spacer, padding
3. `GridView.swift` — pahami LazyVGrid + 3 jenis GridItem
4. `ScrollLayoutView.swift` — pahami ScrollView + LazyVStack/HStack
5. `OverlayBackgroundView.swift` — pahami overlay vs background vs ZStack
6. `GeometryView.swift` — pahami GeometryReader + SafeArea (terakhir karena paling jarang dipakai sehari-hari)
