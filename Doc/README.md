# NavigationLab

Project latihan **Navigation di SwiftUI** untuk developer yang sudah senior di React Native.

Semua pattern navigasi dibangun di sini, lengkap dengan komentar yang mengaitkan konsep SwiftUI ↔ React Native.

## Prasyarat

- macOS + Xcode (versi ini di-build dengan Xcode 26.6)
- Pengetahuan dasar React Native / React Navigation

## Struktur Project

```
NavigationLab/
├── NavigationLabApp.swift              // Entry point (@main) — index.js/AppRegistry
├── ContentView.swift                   // Root component — TabView (Tab.Navigator)
│
├── Models/
│   ├── Item.swift                      // Model data + Identifiable & Hashable
│   └── Step.swift                      // Enum route untuk programmatic nav
│
└── Views/
    ├── ProfileView.swift               // Screen sederhana (basic)
    ├── SettingsView.swift              // Screen sederhana (basic)
    ├── Home/
    │   └── HomeDetailView.swift        // Detail — menerima itemId (route.params)
    ├── Items/
    │   ├── ItemListView.swift          // List + value-based navigation
    │   └── ItemDetailView.swift        // Detail — menerima objek Item
    ├── Sheets/
    │   ├── SheetDemoView.swift         // Demo semua jenis modal
    │   ├── SimpleModalView.swift       // Modal boolean-based
    │   ├── ItemModalView.swift         // Modal item-based (.sheet(item:))
    │   └── FilterView.swift            // Modal dengan NavigationStack + toolbar
    ├── ProgrammaticNav/
    │   ├── ProgrammaticNavView.swift   // NavigationPath + deep link
    │   └── StepView.swift              // Push next / pop to root via @Binding
    └── Tabs/
        ├── HomeNavigation.swift        // Tab Home: List + navigationDestination(Int)
        └── ExploreNavigation.swift     // Tab Explore: toolbar + sheet
```

## Cara Menjalankan

1. Buka `NavigationLab.xcodeproj` di Xcode
2. Pilih simulator iPhone
3. Tekan `Cmd + R`

## Peta Tab (5 Pattern Navigasi)

| Tab | Pattern yang dipelajari | File utama |
|-----|------------------------|------------|
| **Home** | `NavigationStack` + `List` + `navigationDestination(for: Int.self)` | `Views/Tabs/HomeNavigation.swift` |
| **Explore** | Stack + toolbar (headerRight) + sheet | `Views/Tabs/ExploreNavigation.swift` |
| **Items** | Value-based navigation + passing objek data | `Views/Items/ItemListView.swift` |
| **Sheets** | Modal boolean-based & item-based | `Views/Sheets/SheetDemoView.swift` |
| **Nav Demo** | Programmatic nav, deep link, pop to root | `Views/ProgrammaticNav/ProgrammaticNavView.swift` |

## Konsep Kunci (RN ↔ SwiftUI)

| Konsep | SwiftUI | File contoh |
|--------|---------|-------------|
| Root app | `@main` + `WindowGroup` | `NavigationLabApp.swift` |
| Tab navigator | `TabView` + `.tabItem` | `ContentView.swift` |
| Stack navigator | `NavigationStack` | semua file Tabs/ |
| Push screen | `NavigationLink` / `path.append()` | `ItemListView`, `ProgrammaticNavView` |
| Register screen | `.navigationDestination(for:)` | `ItemListView`, `HomeNavigation` |
| Route params | Property `let item: Item` | `ItemDetailView`, `HomeDetailView` |
| goBack | `dismiss()` / `path.removeLast()` | `SimpleModalView`, `StepView` |
| popToTop | `path = NavigationPath()` | `StepView` |
| Modal | `.sheet(isPresented:)` / `.sheet(item:)` | `SheetDemoView` |
| useState | `@State` | `SheetDemoView`, `ProgrammaticNavView` |
| Prop callback | `@Binding` | `StepView` |

## Cara Belajar (Urutan yang Disarankan)

1. Baca `NavigationLabApp.swift` → pahami entry point
2. Baca `ContentView.swift` → pahami struktur tab
3. Baca `Models/Item.swift` + `Models/Step.swift` → pahami kenapa butuh `Hashable`
4. Telusuri satu per satu tab, baca komentar di setiap file
5. Coba modifikasi: ganti data, tambah screen baru, ubah flow navigasi

Lihat **[CHEATSHEET.md](./CHEATSHEET.md)** untuk ringkasan satu-halaman.
