# List & Form Patterns — SwiftUI untuk Developer React Native (TypeScript)

Dokumentasi lengkap List & Form patterns di SwiftUI, dengan analogi React Native di setiap konsep.

## Prasyarat

- Sudah paham FlatList, ScrollView, TextInput, Switch di React Native
- Sudah selesai modul Layout & Container

## Perbedaan Fundamental: FlatList vs List

| React Native | SwiftUI |
|---|---|
| `<FlatList>` + manual styling | `List` — baked-in separator, section, swipe, edit |
| `renderItem` | `ForEach` di dalam `List` |
| `<ScrollView>` + manual input | `Form` — grouped styling otomatis untuk input |
| Library terpisah (Swipeable, DraggableFlatList) | `.swipeActions`, `.onMove`, `.onDelete` — BAWAAN |
| Custom SearchBar component | `.searchable()` — 1 modifier |
| Manual multi-select + state | `List(selection:)` + `EditButton()` |

**Mental model:** Di RN kamu perlu banyak library + setup manual. Di SwiftUI, hampir semua pattern list sudah **built-in sebagai modifier**.

---

## Peta File

```
Views/ListFormDemo/
├── ListFormDemoNavigation.swift   // Tab entry + NavigationStack + menu
├── SwipeActionsView.swift         // Swipe trailing + leading + destructive
├── SearchableListView.swift       // .searchable + filter
├── EditableListView.swift         // Edit mode: reorder + multi-delete
└── FormDemoView.swift             // Form: TextField, Toggle, Picker, DatePicker, Slider
```

---

## 1. Swipe Actions — Gesture Swipe di List Row

### Analog React Native

| React Native | SwiftUI |
|---|---|
| `react-native-gesture-handler` Swipeable | `.swipeActions(edge:)` |
| `renderRightActions={() => [...]}` | `.swipeActions(edge: .trailing) { }` |
| `renderLeftActions={() => [...]}` | `.swipeActions(edge: .leading) { }` |
| Manual styling per tombol | `Button` + `.tint(.color)` |
| Manual auto-close / full swipe | `allowsFullSwipe: true` |

### Kode Dasar

```swift
List {
    ForEach(items, id: \.self) { item in
        Text(item)
            // Trailing = swipe dari KANAN ke kiri (paling umum)
            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                // Tombol pertama (paling dekat) — merah kalau destructive
                Button(role: .destructive) {
                    delete(item)
                } label: {
                    Label("Hapus", systemImage: "trash")
                }

                // Tombol kedua — warna custom
                Button { flag(item) } label: {
                    Label("Flag", systemImage: "flag")
                }
                .tint(.orange)
            }
            // Leading = swipe dari KIRI ke kanan
            .swipeActions(edge: .leading) {
                Button { archive(item) } label: {
                    Label("Archive", systemImage: "archivebox")
                }
                .tint(.purple)
            }
    }
}
```

### Parameter

| Parameter | Fungsi | Default |
|---|---|---|
| `edge: .trailing` | Swipe dari kanan | `.trailing` |
| `edge: .leading` | Swipe dari kiri | — |
| `allowsFullSwipe: true` | Full swipe trigger aksi pertama | `true` |
| `role: .destructive` | Tombol merah | — |
| `.tint(.color)` | Warna custom | Biru |

---

## 2. Searchable — Search Bar Bawaan

### Analog React Native

| React Native | SwiftUI |
|---|---|
| Custom `<SearchBar>` component | `.searchable(text:prompt:)` |
| Manual state + TextInput + filter logic | `@State` + computed property |
| Posisi manual (di atas FlatList) | Otomatis di bawah navigation title |
| Manual show/hide | Otomatis (pull down untuk muncul) |

### Kode Dasar

```swift
struct SearchableListView: View {
    @State private var searchText = ""

    var filtered: [String] {
        if searchText.isEmpty { return allItems }
        return allItems.filter { $0.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        List {
            ForEach(filtered, id: \.self) { item in
                Text(item)
            }
        }
        .searchable(text: $searchText, prompt: "Cari...")
    }
}
```

### Fitur Tambahan

```swift
// Suggestions (autocomplete)
.searchable(text: $searchText) {
    ForEach(suggestions, id: \.self) { suggestion in
        Text(suggestion).searchCompletion(suggestion)
    }
}

// Placement (selalu visible)
.searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always))

// Scope (tabs di bawah search)
.searchScopes($scope) {
    Text("All").tag(Scope.all)
    Text("Active").tag(Scope.active)
}
```

---

## 3. Edit Mode — Reorder & Multi-Select Delete

### Analog React Native

| React Native | SwiftUI |
|---|---|
| `react-native-draggable-flatlist` | `.onMove(perform:)` |
| FlatList + swipe delete | `.onDelete(perform:)` |
| Manual multi-select state | `List(selection: $selection)` |
| Custom "Edit" button | `EditButton()` (bawaan) |
| Manual toolbar "Delete selected" | `if !selection.isEmpty { Button(...) }` |

### Kode Dasar

```swift
struct EditableListView: View {
    @State private var items = ["A", "B", "C", "D"]
    @State private var selection = Set<String>()

    var body: some View {
        List(selection: $selection) {
            ForEach(items, id: \.self) { item in
                Text(item)
            }
            .onDelete { offsets in
                items.remove(atOffsets: offsets)
            }
            .onMove { source, destination in
                items.move(fromOffsets: source, toOffset: destination)
            }
        }
        .toolbar { EditButton() }
    }
}
```

### Penjelasan

| Modifier | Fungsi | Kapan Muncul |
|---|---|---|
| `.onDelete` | Swipe-to-delete satu item | Selalu (tanpa edit mode) |
| `.onMove` | Drag handle untuk reorder | Hanya saat edit mode aktif |
| `EditButton()` | Toggle edit mode (Edit ↔ Done) | Di toolbar |
| `List(selection:)` | Multi-select saat edit mode | Saat edit mode aktif |

---

## 4. Form — Container untuk Input

### Analog React Native

| React Native | SwiftUI Form |
|---|---|
| `<TextInput>` | `TextField` / `SecureField` |
| `<Switch>` | `Toggle` |
| Custom stepper (+/-) | `Stepper` |
| `<Slider>` | `Slider` |
| `<Picker>` / ActionSheet | `Picker` (.menu / .segmented / .wheel) |
| `react-native-datetimepicker` | `DatePicker` |
| `<ScrollView>` + manual sections | `Form` — otomatis grouped |
| Custom section headers | `Section("Title") { }` |

### Kode Dasar

```swift
Form {
    Section("Text") {
        TextField("Username", text: $username)
        SecureField("Password", text: $password)
    }

    Section("Toggles") {
        Toggle("Notifications", isOn: $notif)
        Toggle("Dark Mode", isOn: $dark)
    }

    Section("Picker") {
        Picker("Color", selection: $color) {
            ForEach(colors, id: \.self) { Text($0).tag($0) }
        }
        // Style: .menu (dropdown), .segmented, .wheel, .inline
    }

    Section("Date") {
        DatePicker("Birthday", selection: $date, displayedComponents: .date)
    }

    Section("Range") {
        Stepper("Age: \(age)", value: $age, in: 1...100)
        Slider(value: $volume, in: 0...100)
    }

    Section {
        Button("Submit") { save() }
    }
}
```

### Input Controls Lengkap

| Control | Analog RN | Binding |
|---|---|---|
| `TextField("", text:)` | `<TextInput>` | `$stringState` |
| `SecureField("", text:)` | `<TextInput secureTextEntry>` | `$stringState` |
| `Toggle("", isOn:)` | `<Switch>` | `$boolState` |
| `Stepper("", value:in:)` | Custom +/- buttons | `$intState` |
| `Slider(value:in:)` | `<Slider>` | `$doubleState` |
| `Picker("", selection:)` | `<Picker>` / ActionSheet | `$selectionState` |
| `DatePicker("", selection:)` | `@react-native-community/datetimepicker` | `$dateState` |

### Picker Styles

| Style | Tampilan |
|---|---|
| `.menu` (default) | Dropdown tap (default di Form) |
| `.segmented` | Horizontal tabs (SegmentedControl) |
| `.wheel` | Spinning wheel iOS classic |
| `.inline` | Expanded di tempat |

### TextField Modifiers

```swift
TextField("Email", text: $email)
    .keyboardType(.emailAddress)       // keyboard khusus email
    .textContentType(.emailAddress)    // autofill hint
    .textInputAutocapitalization(.never) // tanpa auto-capitalize
    .autocorrectionDisabled()           // tanpa auto-correct
```

---

## Perbandingan Lengkap: React Native ↔ SwiftUI

| Fitur | React Native | SwiftUI |
|---|---|---|
| Swipe delete | Swipeable / custom | `.swipeActions(edge: .trailing) { Button(role: .destructive) }` |
| Swipe custom actions | renderRightActions | `.swipeActions { Button; Button }` |
| Swipe kiri | renderLeftActions | `.swipeActions(edge: .leading)` |
| Search bar | Custom component | `.searchable(text:prompt:)` |
| Search suggestions | Manual dropdown | `.searchCompletion()` |
| Reorder drag | react-native-draggable-flatlist | `.onMove(perform:)` |
| Multi-select | Manual state + UI | `List(selection:)` + `EditButton()` |
| Edit mode | Custom button + state | `EditButton()` (bawaan) |
| Grouped form | Manual section styling | `Form { Section { } }` |
| Text input | `<TextInput>` | `TextField` |
| Password | `secureTextEntry` | `SecureField` |
| Switch | `<Switch>` | `Toggle` |
| Dropdown select | `<Picker>` / ActionSheet | `Picker` (.menu) |
| Segmented tabs | SegmentedControl | `Picker` (.segmented) |
| Date picker | @react-native-community/datetimepicker | `DatePicker` |
| Slider | `<Slider>` | `Slider` |
| Stepper +/- | Custom component | `Stepper` |

## Aturan Penting

1. **`.swipeActions` hanya di dalam `List`** — tidak bekerja di ScrollView/LazyVStack
2. **`.searchable` butuh `NavigationStack`** — tanpa NavigationStack, search bar tidak muncul
3. **`.onMove` butuh edit mode aktif** — drag handle baru muncul saat EditButton "Edit" di-tap
4. **`List(selection:)` butuh `Hashable` items** — ID harus hashable untuk tracking
5. **`Form` = `List` dengan styling** — semua modifier List juga berlaku di Form
6. **Urutan modifier penting** — `.searchable` harus di view yang ada di dalam NavigationStack
7. **`ForEach` di dalam `List`** — wajib kalau mau `.onDelete` / `.onMove` (bukan langsung `List(items)`)

## Urutan Belajar yang Disarankan

1. `SwipeActionsView.swift` — paling sering dipakai di production
2. `SearchableListView.swift` — hampir semua app perlu search
3. `EditableListView.swift` — pahami edit mode + reorder
4. `FormDemoView.swift` — semua input controls sekaligus
