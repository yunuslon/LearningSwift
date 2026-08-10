# Feedback UI Cheatsheet — SwiftUI untuk Developer React Native

Ringkasan 1 halaman. Detail lengkap: lihat [FEEDBACK_README.md](./FEEDBACK_README.md).

## Mapping Cepat

| React Native | SwiftUI |
|---|---|
| `Alert.alert(title, msg, btns)` | `.alert(title, isPresented:) { btns }` |
| `ActionSheetIOS` | `.confirmationDialog(title, isPresented:) { }` |
| `Alert.prompt` (input) | `.alert { TextField(...) }` |
| `<ActivityIndicator />` | `ProgressView()` |
| `<ActivityIndicator size="large">` | `ProgressView().scaleEffect(2)` |
| Custom progress bar | `ProgressView(value:total:)` |
| Skeleton placeholder | `.redacted(reason: .placeholder)` |
| react-native-toast-message | Custom overlay + animation |
| `<Modal transparent>` | `.overlay { ZStack { } }` |

## Alert

```swift
// Simple
.alert("Info", isPresented: $show) {
    Button("OK", role: .cancel) { }
} message: {
    Text("Pesan penjelasan")
}

// Destructive
.alert("Hapus?", isPresented: $show) {
    Button("Batal", role: .cancel) { }
    Button("Hapus", role: .destructive) { delete() }
}

// Dengan TextField (iOS 16+)
.alert("Rename", isPresented: $show) {
    TextField("Nama", text: $input)
    Button("OK") { save() }
    Button("Batal", role: .cancel) { }
}
```

## confirmationDialog (ActionSheet)

```swift
.confirmationDialog("Pilih", isPresented: $show) {
    Button("Share") { }
    Button("Copy") { }
    Button("Delete", role: .destructive) { }
    Button("Batal", role: .cancel) { }
}
```

## ProgressView

```swift
// Spinner (indeterminate)
ProgressView()
ProgressView("Loading...")
ProgressView().scaleEffect(2).tint(.blue)

// Bar (determinate)
ProgressView(value: 60, total: 100).tint(.green)
```

## Skeleton (.redacted)

```swift
VStack {
    Text("Title").font(.headline)
    Text("Subtitle").font(.body)
}
.redacted(reason: isLoading ? .placeholder : [])
```

## Toast (Custom)

```swift
@State private var toast: String? = nil

.overlay(alignment: .top) {
    if let msg = toast {
        Text(msg).padding().background(.green).cornerRadius(8)
            .transition(.move(edge: .top).combined(with: .opacity))
    }
}
.animation(.spring, value: toast)

func show(_ msg: String) {
    withAnimation { toast = msg }
    Task { try? await Task.sleep(for: .seconds(2.5)); withAnimation { toast = nil } }
}
```

## Overlay Loading (Full Screen)

```swift
.overlay {
    if isLoading {
        ZStack {
            Color.black.opacity(0.3).ignoresSafeArea()
            ProgressView().scaleEffect(1.5).tint(.white)
        }
    }
}
```

## Kapan Pakai Apa

| Situasi | Gunakan |
|---|---|
| Konfirmasi 1-2 opsi | `.alert()` |
| Menu 3+ opsi | `.confirmationDialog()` |
| Loading tanpa durasi | `ProgressView()` |
| Loading dengan % | `ProgressView(value:total:)` |
| Placeholder konten | `.redacted(reason: .placeholder)` |
| Feedback sementara | Custom toast overlay |
| Block UI saat proses | Overlay loading |

## Aturan Penting

1. `isPresented` auto-reset setelah dismiss
2. Multiple `.alert()` bisa di 1 view (beda state)
3. `role: .cancel` selalu di posisi terakhir
4. `.redacted` berlaku ke semua child
5. Toast SwiftUI = custom (tidak ada bawaan)
6. `withAnimation {}` untuk animasi state change
7. `Task.sleep` untuk auto-dismiss (analog setTimeout)
