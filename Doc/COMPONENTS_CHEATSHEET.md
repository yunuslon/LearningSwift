# Components Cheatsheet — SwiftUI untuk Developer React Native

Ringkasan 1 halaman. Detail lengkap: lihat [COMPONENTS_README.md](./COMPONENTS_README.md).

## Mapping Cepat

| React Native / TS | SwiftUI |
|---|---|
| Custom hook `useX()` | `ViewModifier` |
| HOC `withX(Comp)` | `ViewModifier` |
| `children` prop | `@ViewBuilder let content: Content` |
| Render props | `@ViewBuilder let render: (T) -> Content` |
| Slot pattern | Multiple `@ViewBuilder` params |
| Generic `<T extends X>` | `<T: Protocol>` |
| Utils/helpers | `extension Type { }` |
| styled-components | ViewModifier + extension |

## ViewModifier (custom hook/HOC)

```swift
// 1. Definisi
struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content.padding(16).background(Color(.systemBackground)).cornerRadius(12).shadow(radius: 4)
    }
}

// 2. Extension shortcut
extension View {
    func cardStyle() -> some View { modifier(CardStyle()) }
}

// 3. Pakai
Text("Hello").cardStyle()
```

## @ViewBuilder (children)

```swift
// Definisi — terima children
struct CustomCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack { Text(title); content }.padding()
    }
}

// Pakai
CustomCard(title: "Profile") {
    Text("Name")
    Text("Role")
}
```

## @ViewBuilder (slot pattern)

```swift
struct Layout<H: View, B: View>: View {
    @ViewBuilder let header: H
    @ViewBuilder let bodyContent: B  // ⚠️ jangan pakai nama "body" — bentrok View protocol
    // ...
}

Layout { Text("Header") } bodyContent: { Text("Body") }
```

## Generic View

```swift
struct GenericList<T: Identifiable, Content: View>: View {
    let items: [T]
    @ViewBuilder let row: (T) -> Content

    var body: some View {
        ForEach(items) { item in row(item) }
    }
}

GenericList(items: products) { p in Text(p.name) }
GenericList(items: contacts) { c in Text(c.name) }  // sama component!
```

## Extension

```swift
// View
extension View {
    func fullWidth() -> some View { frame(maxWidth: .infinity) }
    @ViewBuilder func `if`<C: View>(_ cond: Bool, transform: (Self) -> C) -> some View {
        if cond { transform(self) } else { self }
    }
}

// String
extension String {
    var capitalizedFirst: String { first!.uppercased() + dropFirst() }
    func truncated(to max: Int) -> String { count <= max ? self : prefix(max) + "..." }
}

// Array (safe subscript)
extension Array {
    subscript(safe i: Int) -> Element? { indices.contains(i) ? self[i] : nil }
}

// Color hex
extension Color { init(hex: String) { ... } }
```

## Kapan Pakai Apa

| Situasi | Pattern |
|---|---|
| Styling berulang (3+ tempat) | `ViewModifier` |
| Component terima children | `@ViewBuilder` |
| Component beda tipe data | Generic `<T>` |
| Utility (format, validate) | `extension` |
| Conditional styling | `.if(condition) { }` extension |
| Design system token | ViewModifier + extension |

## Aturan Penting

1. ViewModifier selalu buat **extension shortcut** — `.myStyle()` bukan `.modifier(MyStyle())`
2. `@ViewBuilder` = agar closure bisa return **multiple views**
3. Generic constraint **minimal** — hanya yang benar-benar dibutuhkan
4. Extension **tidak bisa** tambah stored property — hanya computed + method
5. Conditional modifier pakai `@ViewBuilder func if()`
6. File terpisah untuk modifiers besar: `Modifiers/CardStyle.swift`
