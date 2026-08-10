# Feedback UI — SwiftUI untuk Developer React Native (TypeScript)

Dokumentasi lengkap feedback UI di SwiftUI, dengan analogi React Native di setiap konsep.

## Prasyarat

- Sudah paham `Alert.alert()`, `ActivityIndicator`, toast libraries di React Native
- Sudah selesai modul State Management (@State, @Binding)

## Gambaran Besar

| React Native | SwiftUI | Kapan Pakai |
|---|---|---|
| `Alert.alert("Title", "Msg", buttons)` | `.alert("Title", isPresented:)` | Konfirmasi aksi (1-2 opsi) |
| `ActionSheet` / BottomSheet | `.confirmationDialog()` | Pilihan banyak opsi (3+) |
| `<ActivityIndicator />` | `ProgressView()` | Loading spinner |
| Custom progress bar | `ProgressView(value:total:)` | Upload/download progress |
| Skeleton / Shimmer | `.redacted(reason: .placeholder)` | Placeholder saat loading |
| ToastAndroid / react-native-toast | Custom `.overlay` + animation | Feedback sementara |
| `<Modal transparent>` + spinner | `.overlay { ZStack { ... } }` | Full screen loading |

---

## Peta File

```
Views/FeedbackDemo/
├── FeedbackDemoNavigation.swift   // Tab entry + NavigationStack + menu
├── AlertDemoView.swift            // Alert + confirmationDialog (semua variasi)
├── LoadingDemoView.swift          // ProgressView + .redacted + overlay loading
└── ToastDemoView.swift            // Custom toast/snackbar (tidak ada bawaan)
```

---

## 1. Alert — Popup Dialog Tengah Layar

### Analog React Native

```typescript
// React Native
Alert.alert(
  "Hapus Data?",
  "Aksi ini tidak bisa dibatalkan",
  [
    { text: "Batal", style: "cancel" },
    { text: "Hapus", style: "destructive", onPress: () => deleteData() }
  ]
)
```

```swift
// SwiftUI
.alert("Hapus Data?", isPresented: $showAlert) {
    Button("Batal", role: .cancel) { }
    Button("Hapus", role: .destructive) { deleteData() }
} message: {
    Text("Aksi ini tidak bisa dibatalkan")
}
```

### Variasi Alert

| Variasi | Trigger | Kode |
|---|---|---|
| Sederhana (info) | `$showAlert = true` | `.alert("Info", isPresented: $show) { Button("OK") {} }` |
| Destructive | `$showDelete = true` | `Button("Hapus", role: .destructive) { }` |
| Dengan TextField | `$showInput = true` | `TextField("Name", text: $input)` di dalam alert |
| Item-based | `$item = someData` | `.alert("Title", isPresented:, presenting: item)` |

### Parameter Alert

```swift
.alert(
    "Title",                    // judul dialog
    isPresented: $showAlert     // @State Bool — true = tampil, auto-reset saat dismiss
) {
    // Buttons zone — semua Button di sini jadi tombol dialog
    Button("OK", role: .cancel) { }
    Button("Delete", role: .destructive) { action() }
    TextField("Input", text: $text)  // iOS 16+ mendukung TextField di alert
} message: {
    // Message zone — teks di bawah title
    Text("Pesan penjelasan")
}
```

### Roles

| Role | Tampilan | Kapan |
|---|---|---|
| `.cancel` | Abu-abu, selalu di bawah | Tombol batal |
| `.destructive` | Merah | Aksi berbahaya (hapus) |
| (tanpa role) | Biru default | Aksi biasa |

---

## 2. confirmationDialog — ActionSheet dari Bawah

### Analog React Native

```typescript
// React Native (ActionSheet style)
ActionSheetIOS.showActionSheetWithOptions(
  { options: ["Share", "Copy", "Report", "Cancel"], cancelButtonIndex: 3 },
  (index) => { /* handle */ }
)
```

```swift
// SwiftUI
.confirmationDialog("Pilih Aksi", isPresented: $showSheet) {
    Button("Share") { share() }
    Button("Copy Link") { copy() }
    Button("Report") { report() }
    Button("Batal", role: .cancel) { }
} message: {
    Text("Apa yang ingin kamu lakukan?")
}
```

### Kapan Alert vs confirmationDialog

| Situasi | Gunakan |
|---|---|
| 1-2 opsi (Ya/Tidak, Hapus/Batal) | `.alert()` |
| 3+ opsi / menu aksi | `.confirmationDialog()` |
| Butuh input text | `.alert()` + TextField |
| Konfirmasi berbahaya | `.alert()` + `.destructive` |

---

## 3. ProgressView — Loading Indicators

### Indeterminate (Spinner)

```swift
// Default spinner (kecil, abu-abu)
ProgressView()
// ~ <ActivityIndicator size="small" />

// Dengan label
ProgressView("Loading...")
// ~ <><ActivityIndicator /><Text>Loading...</Text></>

// Custom size + color
ProgressView()
    .scaleEffect(2)      // perbesar 2x
    .tint(.blue)         // warna
// ~ <ActivityIndicator size="large" color="blue" />
```

### Determinate (Progress Bar)

```swift
// Progress bar — value/total
ProgressView(value: 60, total: 100)
    .tint(.green)
// ~ custom <View style={{ width: '60%', height: 4, backgroundColor: 'green' }} />

// Dengan label
ProgressView(value: bytesLoaded, total: totalBytes) {
    Text("Uploading...")
} currentValueLabel: {
    Text("\(Int(bytesLoaded))/\(Int(totalBytes)) MB")
}
```

| Tipe | Kapan | Analog RN |
|---|---|---|
| `ProgressView()` | Tidak tahu durasi | `<ActivityIndicator />` |
| `ProgressView(value:total:)` | Tahu persentase | Custom progress bar |

---

## 4. .redacted — Skeleton/Placeholder

### Analog React Native

```typescript
// React Native
import SkeletonPlaceholder from 'react-native-skeleton-placeholder'
<SkeletonPlaceholder>
    <View style={{ width: 200, height: 20 }} />
    <View style={{ width: 150, height: 15 }} />
</SkeletonPlaceholder>
```

```swift
// SwiftUI — satu modifier untuk SELURUH subtree
VStack {
    Text("John Doe").font(.headline)
    Text("Developer").font(.subheadline)
    Text("Bio text here...").font(.body)
}
.redacted(reason: isLoading ? .placeholder : [])
```

**Cara kerja:** `.redacted(reason: .placeholder)` otomatis mengganti SEMUA Text dan Image di bawahnya menjadi placeholder abu-abu — layout tetap preserved, hanya konten yang di-mask.

**Keuntungan vs RN:** Tidak perlu buat skeleton layout terpisah — cukup 1 modifier di view yang sudah ada.

---

## 5. Toast / Snackbar — Custom (Tidak Ada Bawaan)

### Analog React Native

```typescript
// react-native-toast-message
Toast.show({ type: 'success', text1: 'Berhasil!' })
// Otomatis hilang setelah beberapa detik
```

### SwiftUI — Implementasi Custom

```swift
@State private var toastMessage: String? = nil

var body: some View {
    ContentView()
        .overlay(alignment: .top) {
            if let message = toastMessage {
                Text(message)
                    .padding()
                    .background(Color.green)
                    .cornerRadius(8)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.spring, value: toastMessage)
}

func showToast(_ msg: String) {
    withAnimation { toastMessage = msg }
    Task {
        try? await Task.sleep(for: .seconds(2.5))
        withAnimation { toastMessage = nil }
    }
}
```

### Komponen Toast Pattern

| Langkah | Kode |
|---|---|
| State | `@State var toast: String? = nil` |
| Tampilkan | `withAnimation { toast = "message" }` |
| Auto-dismiss | `Task { try? await Task.sleep(...); toast = nil }` |
| UI | `.overlay { if let t = toast { ToastView(t) } }` |
| Animasi | `.transition(.move(edge: .top))` + `.animation(value:)` |

---

## 6. Overlay Loading — Full Screen

```swift
.overlay {
    if isLoading {
        ZStack {
            Color.black.opacity(0.3).ignoresSafeArea()
            VStack {
                ProgressView().scaleEffect(1.5).tint(.white)
                Text("Loading...").foregroundStyle(.white)
            }
            .padding(24)
            .background(.ultraThinMaterial)
            .cornerRadius(12)
        }
    }
}
```

| React Native | SwiftUI |
|---|---|
| `<Modal transparent visible={loading}>` | `.overlay { if isLoading { ZStack { } } }` |
| `<View style={styles.backdrop}>` | `Color.black.opacity(0.3).ignoresSafeArea()` |
| `<ActivityIndicator size="large">` | `ProgressView().scaleEffect(1.5)` |

---

## Perbandingan Lengkap

| Fitur | React Native | SwiftUI |
|---|---|---|
| Alert popup | `Alert.alert(title, msg, buttons)` | `.alert(title, isPresented:) { buttons }` |
| ActionSheet | `ActionSheetIOS` / BottomSheet | `.confirmationDialog()` |
| Alert + input | `Alert.prompt` (iOS only) | `.alert { TextField(...) }` |
| Spinner | `<ActivityIndicator />` | `ProgressView()` |
| Progress bar | Custom / library | `ProgressView(value:total:)` |
| Skeleton | react-native-skeleton-placeholder | `.redacted(reason: .placeholder)` |
| Toast | react-native-toast-message | Custom overlay + animation |
| Full screen loading | `<Modal transparent>` + spinner | `.overlay { ZStack { } }` |
| Haptic feedback | `Vibration` / expo-haptics | `UIImpactFeedbackGenerator` |

## Aturan Penting

1. **`.alert()` isPresented otomatis di-reset** — SwiftUI set `false` setelah dismiss
2. **Bisa multiple `.alert()` di satu view** — masing-masing trigger state berbeda
3. **`.confirmationDialog` untuk 3+ opsi** — jangan pakai alert untuk banyak opsi
4. **`.redacted` berlaku ke SEMUA child** — cukup taruh di parent
5. **Toast butuh custom** — SwiftUI tidak punya bawaan
6. **`withAnimation { }` untuk animasi toast** — wrap state change
7. **`Task.sleep` untuk auto-dismiss** — async delay (analog setTimeout)
8. **role: .cancel selalu muncul terakhir** — Apple design guideline

## Urutan Belajar

1. `AlertDemoView.swift` — paling sering dipakai
2. `LoadingDemoView.swift` — setiap app perlu loading state
3. `ToastDemoView.swift` — pattern custom yang reusable
