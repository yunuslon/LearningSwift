# SwiftUI Navigation Cheatsheet — untuk Developer React Native

Ringkasan satu-halaman: mapping React Native → SwiftUI untuk navigation & state.

## Navigation (Stack)

| React Native | SwiftUI |
|---|---|
| `<NavigationContainer>` | `NavigationStack { }` |
| `<Stack.Screen name="Detail">` | `.navigationDestination(for: Type.self) { value in ... }` |
| `navigation.navigate('Detail', { id })` | `NavigationLink(value: item)` atau `path.append(value)` |
| `navigation.goBack()` | `dismiss()` atau `path.removeLast()` |
| `navigation.popToTop()` | `path = NavigationPath()` |
| `route.params` | Property `let item: Item` di struct destination |
| `options.title` | `.navigationTitle("Title")` |
| Deep link / multi-push | `path.append(a); path.append(b); path.append(c)` |

## Kode Dasar — Stack

```swift
NavigationStack {
    List(items) { item in
        NavigationLink(value: item) { Text(item.title) }
    }
    .navigationTitle("List")
    .navigationDestination(for: Item.self) { item in
        ItemDetailView(item: item)
    }
}
```

## Kode Dasar — Programmatic

```swift
@State private var path = NavigationPath()

NavigationStack(path: $path) {
    Button("Push") { path.append(Step.two) }
    .navigationDestination(for: Step.self) { step in
        StepView(step: step, path: $path)   // pass $path utk kontrol dari child
    }
}
```

## Tab Navigator

```swift
TabView {
    HomeNavigation()
        .tabItem { Image(systemName: "house.fill"); Text("Home") }
    ExploreNavigation()
        .tabItem { Image(systemName: "safari.fill"); Text("Explore") }
}
```

> Setiap tab membungkus screen-nya dengan `NavigationStack` sendiri.

## Modal / Sheet

| Cara | Kapan dipakai | Kode |
|---|---|---|
| `.sheet(isPresented:)` | Modal tanpa data penting | `.sheet(isPresented: $show) { ModalView() }` |
| `.sheet(item:)` | Modal butuh data → auto dismiss saat nil | `.sheet(item: $selected) { item in ModalView(item: item) }` |
| Dismiss | Di dalam modal | `@Environment(\.dismiss) var dismiss` → `dismiss()` |

## State (React hooks ↔ Property Wrapper)

| React | SwiftUI |
|---|---|
| `const [x, setX] = useState()` | `@State private var x = ...` |
| Parent → child (props) | `let item: Item` |
| Child → parent (callback) | `@Binding var value: Type` |
| Global store (Context/Redux) | `@Observable` / `@Environment` |
| `useEffect` (mount) | `.onAppear { }` / `.task { }` |
| `key` prop di list | `Identifiable` (wajib punya `id`) |

> Detail lengkap state management: lihat **[STATE_README.md](./STATE_README.md)** dan **[STATE_CHEATSHEET.md](./STATE_CHEATSHEET.md)**

## Aturan Penting

- `navigationDestination(for:)` **jangan** ditaruh di dalam `List`/`LazyVStack` — harus di level `NavigationStack`.
- Nilai yang di-passing ke `NavigationLink(value:)` harus **`Hashable`**, dan tipenya harus cocok dengan `navigationDestination(for:)`.
- `@State` punya **single source of truth** — SwiftUI auto re-render saat berubah.
- String-based `NavigationLink(destination:)` cepat tapi **tidak bisa** dipicu programmatic.

## Struktur Folder yang Disarankan

```
Models/        // data + enum route
Views/
  Tabs/        // root tiap tab (membungkus NavigationStack)
  Home/        // screen sesuai fitur
  Sheets/      // modal/sheet
  ProgrammaticNav/
```

## Shortcut Xcode yang Berguna

| Shortcut | Fungsi |
|---|---|
| `Cmd + R` | Build & run |
| `Cmd + Shift + Y` | Toggle console/debug area |
| `Cmd + Option + Enter` | Buka preview canvas |
| `Cmd + K` | Clean console |
