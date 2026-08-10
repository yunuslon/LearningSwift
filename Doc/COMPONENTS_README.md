# Custom Components & ViewModifier — SwiftUI untuk Developer React Native (TypeScript)

Dokumentasi lengkap reusability patterns di SwiftUI, dengan analogi React Native / TypeScript di setiap konsep.

## Prasyarat

- Sudah paham custom hooks, HOC, render props, generic components di React/TypeScript
- Sudah selesai modul Layout & State Management

## Perbedaan Fundamental

| React Native / TypeScript | SwiftUI |
|---|---|
| Custom hook `useX()` | `ViewModifier` |
| HOC `withX(Component)` | `ViewModifier` |
| `children` prop | `@ViewBuilder` |
| Render props `renderItem={(item) => ...}` | `@ViewBuilder let content: (T) -> Content` |
| Generic component `<T extends X>` | `struct MyView<T: Protocol>: View` |
| Utility functions `utils/format.ts` | `extension Type { }` |
| styled-components | `ViewModifier` + extension shortcut |
| `Array.prototype.x` (hack) | `extension Array { }` (first-class) |

---

## Peta File

```
Views/ComponentsDemo/
├── ComponentsDemoNavigation.swift  // Tab entry + menu
├── ViewModifierDemoView.swift      // ViewModifier (custom hook/HOC analog)
├── ViewBuilderDemoView.swift       // @ViewBuilder (children/render props)
├── ReusableComponentView.swift     // Generic views (generic component)
└── ExtensionDemoView.swift         // Extension (utility methods)
```

---

## 1. ViewModifier — analog Custom Hook / HOC

### Konsep

ViewModifier = struct yang membungkus view dengan styling/behavior tambahan. Reusable di semua view.

| React Native | SwiftUI |
|---|---|
| `useCardStyle()` → style object | `.cardStyle()` → ViewModifier |
| `withBadge(Component, count)` | `.badge(count: 3)` → ViewModifier |
| `styled(View)\`...\`` | struct conform `ViewModifier` |

### Cara Buat

```swift
// 1. Struct conform ViewModifier
struct CardStyle: ViewModifier {
    var cornerRadius: CGFloat = 12

    // content = view asli (seperti children/WrappedComponent)
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(Color(.systemBackground))
            .cornerRadius(cornerRadius)
            .shadow(radius: 4)
    }
}

// 2. Extension shortcut (best practice)
extension View {
    func cardStyle(cornerRadius: CGFloat = 12) -> some View {
        modifier(CardStyle(cornerRadius: cornerRadius))
    }
}

// 3. Pakai
Text("Hello").cardStyle()
VStack { ... }.cardStyle(cornerRadius: 24)
```

### Kapan Bikin ViewModifier

- Styling yang dipakai **3+ tempat**
- Modifier chain yang panjang (5+ modifiers berulang)
- Butuh parameter yang bisa dikonfigurasi
- Logika conditional (shimmer, badge count)
- Design system / theming

---

## 2. @ViewBuilder — analog children / render props

### Konsep

`@ViewBuilder` memungkinkan component menerima **multiple views** sebagai content — seperti `children` di React.

| React Native | SwiftUI |
|---|---|
| `<Card>{children}</Card>` | `CustomCard(title: "...") { content }` |
| `renderItem={(item) => <Row />}` | `@ViewBuilder let rowContent: (T) -> Content` |
| `<Layout header={...} body={...} />` | Multiple `@ViewBuilder` params (slot pattern) |

### Pattern: Children (1 slot)

```swift
struct CustomCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content   // = children

    var body: some View {
        VStack { Text(title); content }
            .padding()
            .background(Color(.systemGray6))
    }
}

// Pemakaian (trailing closure = children)
CustomCard(title: "Profile") {
    Text("Yunus")
    Text("Developer")
}
```

### Pattern: Multiple Slots

```swift
struct SectionCard<Header: View, BodyContent: View>: View {
    @ViewBuilder let header: Header
    @ViewBuilder let bodyContent: BodyContent
    // ⚠️ JANGAN pakai nama "body" atau "Body" — bentrok dengan View protocol!

    var body: some View {
        VStack {
            header.background(Color.blue.opacity(0.1))
            bodyContent
        }
    }
}

// Pemakaian
SectionCard {
    Text("Header slot")
} bodyContent: {
    Text("Body slot")
}
```

### Pattern: AsyncButton (behavior + children)

```swift
struct AsyncButton<Label: View>: View {
    let action: () async -> Void
    @ViewBuilder let label: Label
    @State private var isLoading = false

    var body: some View {
        Button {
            isLoading = true
            Task { await action(); isLoading = false }
        } label: {
            HStack { if isLoading { ProgressView() }; label }
        }
    }
}
```

---

## 3. Generic Reusable View — analog Generic Component

### Konsep

Generic view bekerja dengan **tipe data apapun** — sama seperti generic component TypeScript.

| TypeScript | Swift |
|---|---|
| `function List<T extends Item>(props: { items: T[] })` | `struct GenericList<T: Identifiable, Content: View>: View` |
| `<FlatList<Post> data={posts} renderItem={...} />` | `GenericList(items: posts) { post in ... }` |

### Kode Dasar

```swift
struct GenericListCard<T: Identifiable, Content: View>: View {
    let items: [T]                              // data generic
    @ViewBuilder let rowContent: (T) -> Content // render function

    var body: some View {
        ForEach(items) { item in
            rowContent(item)
        }
    }
}

// Pakai dengan Product
GenericListCard(items: products) { product in
    Text(product.name)
}

// Pakai dengan Contact — SAMA component!
GenericListCard(items: contacts) { contact in
    Text(contact.name)
}
```

### Pattern: LoadingContainer (generic state handler)

```swift
enum LoadingState<T> {
    case idle, loading, loaded(T), error(String)
}

struct LoadingContainer<T, Content: View>: View {
    let state: LoadingState<T>
    let retryAction: () async -> Void
    @ViewBuilder let content: (T) -> Content

    var body: some View {
        switch state {
        case .loading:  ProgressView()
        case .loaded(let data): content(data)
        case .error(let msg): Button("Retry") { Task { await retryAction() } }
        case .idle: Color.clear
        }
    }
}
```

---

## 4. Extension — analog Utility Functions

### Konsep

Extension menambahkan method/property ke tipe yang **sudah ada** tanpa modifikasi source.

| TypeScript | Swift |
|---|---|
| `utils/string.ts` (standalone functions) | `extension String { func x() }` |
| `Array.prototype.last` (hack, unsafe) | `extension Array { var last }` (first-class, safe) |
| Tidak bisa extend built-in types cleanly | Extension = first-class citizen |

### Contoh Extension

```swift
// View extension
extension View {
    func fullWidth() -> some View {
        frame(maxWidth: .infinity)
    }
    
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition { transform(self) } else { self }
    }
}

// String extension
extension String {
    var capitalizedFirst: String {
        guard let first = self.first else { return self }
        return first.uppercased() + dropFirst()
    }
    
    func truncated(to max: Int) -> String {
        count <= max ? self : String(prefix(max)) + "..."
    }
}

// Date extension
extension Date {
    var relativeFormatted: String {
        RelativeDateTimeFormatter().localizedString(for: self, relativeTo: Date())
    }
}

// Array extension (safe subscript — tidak crash!)
extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

// Color extension (hex)
extension Color {
    init(hex: String) { ... }
}
```

---

## Perbandingan Lengkap

| Pattern RN/TS | SwiftUI | File |
|---|---|---|
| Custom hook `useX()` | `ViewModifier` struct + extension | `ViewModifierDemoView.swift` |
| HOC `withX(Component)` | `ViewModifier` (sama) | `ViewModifierDemoView.swift` |
| styled-components | `ViewModifier` + shortcut | `ViewModifierDemoView.swift` |
| `children` prop | `@ViewBuilder let content: Content` | `ViewBuilderDemoView.swift` |
| Render props | `@ViewBuilder let render: (T) -> Content` | `ViewBuilderDemoView.swift` |
| Slot pattern | Multiple `@ViewBuilder` params | `ViewBuilderDemoView.swift` |
| Generic component `<T>` | `struct X<T: Protocol>: View` | `ReusableComponentView.swift` |
| `FlatList<T>` generic | `GenericList<T: Identifiable>` | `ReusableComponentView.swift` |
| Utils/helpers | `extension Type { }` | `ExtensionDemoView.swift` |
| Type guards | Extension + computed property | `ExtensionDemoView.swift` |

## Aturan Penting

1. **ViewModifier untuk styling berulang** — jangan copy-paste 5+ modifiers
2. **Extension shortcut WAJIB** — `Text("").myStyle()` bukan `Text("").modifier(MyStyle())`
3. **@ViewBuilder untuk "children"** — tanpa ini, closure hanya bisa return 1 view
4. **Generic constraint minimal** — `<T: Identifiable>` bukan `<T: Identifiable & Hashable & Codable>` kecuali benar-benar butuh
5. **Extension BUKAN subclass** — tidak bisa tambah stored property, hanya computed + method
6. **Conditional modifier pakai @ViewBuilder** — `func if()` pattern untuk conditional styling
7. **Satu file = satu concern** — ViewModifiers bisa di file terpisah (`Modifiers/CardStyle.swift`)
8. **JANGAN pakai nama `body` atau `Body` untuk property/generic** — bentrok dengan View protocol `var body: some View`

## Urutan Belajar

1. `ViewModifierDemoView.swift` — paling sering dipakai (DRY styling)
2. `ViewBuilderDemoView.swift` — cara buat component yang terima children
3. `ReusableComponentView.swift` — generic component untuk design system
4. `ExtensionDemoView.swift` — utility helpers untuk productivity
