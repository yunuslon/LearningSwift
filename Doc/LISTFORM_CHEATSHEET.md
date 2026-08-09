# List & Form Cheatsheet — SwiftUI untuk Developer React Native

Ringkasan 1 halaman. Detail lengkap: lihat [LISTFORM_README.md](./LISTFORM_README.md).

## Mapping Cepat RN → SwiftUI

| React Native | SwiftUI |
|---|---|
| Swipeable renderRightActions | `.swipeActions(edge: .trailing) { }` |
| Swipeable renderLeftActions | `.swipeActions(edge: .leading) { }` |
| Custom SearchBar | `.searchable(text:prompt:)` |
| DraggableFlatList | `.onMove(perform:)` |
| FlatList swipe-delete | `.onDelete(perform:)` |
| Manual edit button | `EditButton()` |
| Manual multi-select | `List(selection: $set)` |
| TextInput | `TextField` / `SecureField` |
| Switch | `Toggle` |
| Picker / ActionSheet | `Picker` (.menu/.segmented/.wheel) |
| DateTimePicker | `DatePicker` |
| Slider | `Slider` |
| Custom +/- stepper | `Stepper` |

## Swipe Actions

```swift
Text(item)
    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
        Button(role: .destructive) { delete(item) } label: {
            Label("Hapus", systemImage: "trash")
        }
        Button { flag(item) } label: {
            Label("Flag", systemImage: "flag")
        }
        .tint(.orange)
    }
    .swipeActions(edge: .leading) {
        Button { archive(item) } label: {
            Label("Archive", systemImage: "archivebox")
        }
        .tint(.purple)
    }
```

## Searchable

```swift
List {
    ForEach(filtered, id: \.self) { Text($0) }
}
.searchable(text: $searchText, prompt: "Cari...")

// Filter (computed property)
var filtered: [String] {
    searchText.isEmpty ? all : all.filter { $0.localizedCaseInsensitiveContains(searchText) }
}
```

## Edit Mode (Reorder + Delete)

```swift
List(selection: $selection) {
    ForEach(items, id: \.self) { Text($0) }
        .onDelete { items.remove(atOffsets: $0) }
        .onMove { items.move(fromOffsets: $0, toOffset: $1) }
}
.toolbar { EditButton() }
```

## Form (Input Controls)

```swift
Form {
    Section("Text") {
        TextField("Name", text: $name)
        SecureField("Password", text: $pass)
    }
    Section("Toggle") {
        Toggle("Dark Mode", isOn: $dark)
    }
    Section("Picker") {
        Picker("Color", selection: $color) {
            ForEach(colors, id: \.self) { Text($0).tag($0) }
        }
        Picker("Size", selection: $size) { ... }
            .pickerStyle(.segmented)
    }
    Section("Date") {
        DatePicker("Birthday", selection: $date, displayedComponents: .date)
    }
    Section("Range") {
        Stepper("Age: \(age)", value: $age, in: 1...100)
        Slider(value: $vol, in: 0...100)
    }
}
```

## TextField Modifiers

```swift
TextField("Email", text: $email)
    .keyboardType(.emailAddress)
    .textContentType(.emailAddress)
    .textInputAutocapitalization(.never)
    .autocorrectionDisabled()
```

## Aturan Penting

1. `.swipeActions` hanya di dalam `List` (bukan ScrollView)
2. `.searchable` butuh `NavigationStack` di atasnya
3. `.onMove` muncul hanya saat edit mode aktif
4. `ForEach` wajib di dalam `List` untuk `.onDelete`/`.onMove`
5. `Form` = `List` dengan styling — modifier List berlaku juga
6. `allowsFullSwipe: true` → full swipe trigger aksi pertama
7. `role: .destructive` → tombol merah otomatis
