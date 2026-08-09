# Layout Cheatsheet — SwiftUI untuk Developer React Native

Ringkasan 1 halaman. Detail lengkap: lihat [LAYOUT_README.md](./LAYOUT_README.md).

## Mapping Cepat RN → SwiftUI

| React Native | SwiftUI |
|---|---|
| `flexDirection: 'column'` | `VStack` |
| `flexDirection: 'row'` | `HStack` |
| `position: 'absolute'` | `ZStack` / `.overlay` |
| `alignItems: 'flex-start'` | `alignment: .leading` (V) / `.top` (H) |
| `alignItems: 'center'` | `alignment: .center` |
| `justifyContent: 'space-between'` | `A; Spacer(); B` |
| `gap: 12` | `spacing: 12` |
| `flex: 1` | `Spacer()` / `.frame(maxWidth: .infinity)` |
| `width: 200, height: 50` | `.frame(width: 200, height: 50)` |
| `width: '100%'` | `.frame(maxWidth: .infinity)` |
| `padding: 16` | `.padding(16)` |
| `paddingHorizontal: 16` | `.padding(.horizontal, 16)` |
| `margin` | **TIDAK ADA** (pakai spacing/padding parent) |
| `borderRadius: 8` | `.cornerRadius(8)` |
| `backgroundColor` | `.background(Color.x)` |
| `FlatList numColumns={3}` | `LazyVGrid(columns: [.flexible() x3])` |
| `Dimensions.get('window')` | `GeometryReader { geo.size }` |
| `useSafeAreaInsets()` | `geo.safeAreaInsets` |
| `<SafeAreaView>` | Default (sudah ON) |
| `<ScrollView>` | `ScrollView { }` |
| `<FlatList>` | `ScrollView { LazyVStack { } }` |
| `transform: translate` | `.offset(x:y:)` |

## Stacks

```swift
// Vertikal (default)
VStack(alignment: .leading, spacing: 12) { A; B; C }

// Horizontal
HStack(alignment: .center, spacing: 8) { A; B; C }

// Overlap
ZStack(alignment: .bottomTrailing) { Background; Foreground }
```

## Frame & Spacer

```swift
// Fixed size
Text("Box").frame(width: 200, height: 50)

// Full width
Text("Wide").frame(maxWidth: .infinity)

// Space-between
HStack { Text("L"); Spacer(); Text("R") }

// Padding
Text("X").padding(16)
Text("X").padding(.horizontal, 16)
Text("X").padding(.leading, 32)
```

## Grid

```swift
// 3 kolom sama rata
LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
    ForEach(items) { item in ItemCell(item: item) }
}

// Auto-fit (responsive)
LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))]) { ... }

// Mixed: fixed + flexible
LazyVGrid(columns: [GridItem(.fixed(80)), GridItem(.flexible()), GridItem(.fixed(60))]) { ... }
```

## ScrollView

```swift
// Vertikal lazy (FlatList analog)
ScrollView {
    LazyVStack(spacing: 8) {
        ForEach(items) { item in Row(item: item) }
    }
}

// Horizontal
ScrollView(.horizontal, showsIndicators: false) {
    LazyHStack(spacing: 12) { ... }
}

// Programmatic scroll
ScrollViewReader { proxy in
    ScrollView { ForEach(items) { item in Text(item).id(item.id) } }
    Button("Top") { proxy.scrollTo(items[0].id) }
}
```

## GeometryReader

```swift
GeometryReader { geo in
    let w = geo.size.width          // screen width
    let h = geo.size.height         // screen height
    let top = geo.safeAreaInsets.top // safe area top
    
    RoundedRectangle(cornerRadius: 8)
        .frame(width: w * 0.7)      // 70% lebar
}
.frame(height: 200)  // WAJIB set height di ScrollView
```

## Overlay & Background

```swift
// Badge di atas icon
Image(systemName: "bell")
    .overlay(alignment: .topTrailing) {
        Circle().fill(.red).frame(width: 12, height: 12)
    }

// Background custom
Text("Hello")
    .padding()
    .background(RoundedRectangle(cornerRadius: 8).fill(.blue.opacity(0.1)))

// Offset (translate)
Text("Geser").offset(x: 20, y: -10)
```

## Kapan Pakai Apa

| Kebutuhan | Gunakan |
|---|---|
| Susun vertikal | `VStack` |
| Susun horizontal | `HStack` |
| Overlap / badge / caption | `.overlay` atau `ZStack` |
| Background / border | `.background` |
| Full width | `.frame(maxWidth: .infinity)` |
| Dorong ke ujung | `Spacer()` |
| Grid multi-column | `LazyVGrid` |
| List + swipe/edit | `List` |
| Scroll custom | `ScrollView + LazyVStack` |
| Ukuran layar / responsive | `GeometryReader` |
| Ignore notch | `.ignoresSafeArea()` |
| Floating bar | `.safeAreaInset(edge:)` |

## Aturan Penting

1. **Tidak ada margin** — pakai `spacing` atau padding parent
2. **Urutan modifier penting** — `.padding().background()` ≠ `.background().padding()`
3. **GeometryReader greedy** — selalu beri `.frame()` di ScrollView
4. **Safe area default ON** — `.ignoresSafeArea()` untuk override
5. **Spacer() hanya di dalam Stack** — di luar = tidak efek
6. **ZStack: child pertama = layer belakang**
7. **LazyVStack butuh ScrollView** — tanpa ScrollView tidak lazy
