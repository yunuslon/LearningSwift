# Animation & Transition — SwiftUI untuk Developer React Native (TypeScript)

Dokumentasi lengkap animasi di SwiftUI, dengan analogi React Native / Reanimated di setiap konsep.

## Prasyarat

- Sudah paham Animated API / Reanimated di React Native
- Sudah selesai modul State Management (@State) — animasi berbasis state change

## Perbedaan Fundamental: Imperative vs Declarative

| React Native (Animated/Reanimated) | SwiftUI |
|---|---|
| `Animated.Value(0)` → manual value | Cukup `@State` biasa |
| `Animated.timing(val, { toValue })` | `withAnimation { state = value }` |
| `interpolate(input, output)` | Tidak perlu — SwiftUI interpolasi otomatis |
| `useAnimatedStyle` | Tidak perlu — modifier langsung reaktif |
| `withTiming`, `withSpring` | `withAnimation(.spring)` |
| `entering: FadeIn` | `.transition(.opacity)` |
| `sharedTransitionTag` | `.matchedGeometryEffect(id:in:)` |

**Mental model:** Di RN kamu buat "animated value" lalu manual drive-nya. Di SwiftUI, cukup ubah state → SwiftUI otomatis animasikan SEMUA visual yang berubah.

---

## Peta File

```
Views/AnimationDemo/
├── AnimationDemoNavigation.swift  // Tab entry + menu
├── BasicAnimationView.swift       // withAnimation + .animation (explicit vs implicit)
├── SpringAnimationView.swift      // Spring presets + timing curves comparison
├── TransitionDemoView.swift       // .transition (masuk/keluar view lifecycle)
└── MatchedGeometryView.swift      // matchedGeometryEffect (shared element)
```

---

## 1. withAnimation — Explicit Animation

**"Animasikan perubahan state INI sekarang"**

```swift
// Ubah state DI DALAM withAnimation → semua visual yang bergantung pada state OTOMATIS dianimasi
withAnimation(.easeInOut(duration: 0.5)) {
    isExpanded.toggle()   // state berubah → UI teranimate
}
```

| React Native | SwiftUI |
|---|---|
| `Animated.timing(val, { toValue: 1, duration: 500 }).start()` | `withAnimation(.easeInOut(duration: 0.5)) { state = value }` |
| `withTiming(1, { duration: 500 })` (Reanimated) | sama |
| `LayoutAnimation.configureNext(...)` | mirip, tapi lebih presisi |

**Keuntungan:** Tidak perlu create animated value, interpolate, atau useAnimatedStyle. Cukup ubah state biasa.

---

## 2. .animation — Implicit Animation

**"SELALU animasikan setiap kali value ini berubah"**

```swift
Circle()
    .offset(x: offsetX)
    .animation(.spring, value: offsetX)   // setiap offsetX berubah → animasi otomatis
```

| Perbedaan | withAnimation (explicit) | .animation (implicit) |
|---|---|---|
| Kontrol | Kamu pilih KAPAN | SELALU saat value berubah |
| Scope | Semua view yang depend | Hanya modifier di atas `.animation` |
| Cocok untuk | One-time action (tap) | Continuous (slider, drag) |

---

## 3. Timing Curves — Jenis Animasi

### Standard Curves

| Curve | Perilaku | Analog RN |
|---|---|---|
| `.linear` | Kecepatan konstan | `Easing.linear` |
| `.easeIn` | Mulai lambat, akhir cepat | `Easing.in(Easing.ease)` |
| `.easeOut` | Mulai cepat, akhir lambat | `Easing.out(Easing.ease)` |
| `.easeInOut` | Lambat-cepat-lambat | `Easing.inOut(Easing.ease)` |

### Spring Presets (REKOMENDASI Apple)

| Preset | Perilaku | Analog RN |
|---|---|---|
| `.spring()` | Spring default | `withSpring(val)` |
| `.bouncy` | Bounce tinggi | `withSpring(val, { damping: 5 })` |
| `.smooth` | Tanpa bounce (halus) | `withSpring(val, { damping: 20 })` |
| `.snappy` | Cepat + responsif | `withSpring(val, { stiffness: 300 })` |

### Custom Spring

```swift
// Cara 1: duration + bounce
.spring(duration: 0.6, bounce: 0.3)

// Cara 2: response + damping
.spring(response: 0.5, dampingFraction: 0.6)
```

| Parameter | Efek |
|---|---|
| `duration` | Berapa lama (detik) |
| `bounce` | 0 = no bounce → 1 = max bounce |
| `response` | Seberapa cepat merespon |
| `dampingFraction` | 0 = infinite bounce → 1 = no bounce |

### Modifikasi Animasi

```swift
.spring(duration: 0.5)
    .delay(0.3)                    // tunggu 0.3 detik sebelum mulai
    .speed(2)                      // 2x lebih cepat
    .repeatCount(3)                // ulangi 3 kali
    .repeatForever(autoreverses: true)  // loop infinite (pulse effect)
```

---

## 4. Transition — Animasi Masuk/Keluar View

**Transition ≠ Animation biasa.** Transition khusus untuk saat view **ditambahkan** atau **dihapus** dari view hierarchy (conditional rendering).

| React Native (Reanimated) | SwiftUI |
|---|---|
| `entering={FadeIn}` | `.transition(.opacity)` |
| `entering={SlideInLeft}` | `.transition(.slide)` |
| `entering={ZoomIn}` | `.transition(.scale)` |
| `entering={FadeInUp}` | `.transition(.move(edge: .bottom).combined(with: .opacity))` |
| `exiting={FadeOut}` | Otomatis reverse (atau `.asymmetric`) |

### Kode Dasar

```swift
if showView {
    Text("Hello!")
        .transition(.opacity)   // fade in saat muncul, fade out saat hilang
}

// WAJIB withAnimation agar transition bekerja
Button("Toggle") {
    withAnimation { showView.toggle() }
}
```

### Semua Transition Built-in

| Transition | Efek |
|---|---|
| `.opacity` | Fade in/out |
| `.slide` | Geser dari kiri |
| `.scale` | Zoom in/out dari titik |
| `.move(edge: .top)` | Slide dari atas |
| `.move(edge: .bottom)` | Slide dari bawah |
| `.move(edge: .leading)` | Slide dari kiri |
| `.move(edge: .trailing)` | Slide dari kanan |
| `.push(from: .bottom)` | Push + fade |
| `.combined(with:)` | Gabung 2 transition |
| `.asymmetric(insertion:removal:)` | Beda animasi masuk/keluar |

### Asymmetric (beda masuk vs keluar)

```swift
.transition(.asymmetric(
    insertion: .move(edge: .leading).combined(with: .opacity),
    removal: .move(edge: .trailing).combined(with: .opacity)
))
// Masuk dari kiri, keluar ke kanan
```

---

## 5. matchedGeometryEffect — Shared Element Transition

**View yang "berpindah" dari posisi A ke posisi B dengan animasi smooth.**

| React Native | SwiftUI |
|---|---|
| `react-native-shared-element` | `.matchedGeometryEffect(id:in:)` |
| `sharedTransitionTag` (Reanimated) | `@Namespace` + ID string |
| Manual setup di navigation | Otomatis di if/else |

### Kode Dasar

```swift
@Namespace private var animation

if isExpanded {
    // VIEW B — besar
    RoundedRectangle(cornerRadius: 20)
        .frame(height: 200)
        .matchedGeometryEffect(id: "hero", in: animation)
} else {
    // VIEW A — kecil
    RoundedRectangle(cornerRadius: 12)
        .frame(width: 80, height: 80)
        .matchedGeometryEffect(id: "hero", in: animation)
}

Button("Toggle") {
    withAnimation(.spring) { isExpanded.toggle() }
}
```

### Aturan matchedGeometryEffect

1. Hanya **1 view** dengan ID yang sama boleh muncul sekaligus
2. Pakai `if/else` untuk toggle (bukan opacity)
3. `@Namespace` harus di View yang **SAMA** (bukan lintas file)
4. Jangan pakai untuk animasi sederhana — overkill
5. ID harus `String` (atau Hashable)

### Use Case Nyata

- Thumbnail → fullscreen image
- List item → detail card
- Tab indicator yang sliding
- Hero animation antar state

---

## Animatable Properties

View properties yang bisa dianimasi (semua otomatis):

| Property | Modifier |
|---|---|
| Posisi | `.offset(x:y:)`, `.position(x:y:)` |
| Ukuran | `.frame(width:height:)`, `.scaleEffect()` |
| Rotasi | `.rotationEffect(.degrees())` |
| Opacity | `.opacity()` |
| Warna | `.foregroundStyle()`, `.background()` |
| Corner radius | `.cornerRadius()` |
| Shadow | `.shadow(radius:)` |
| Blur | `.blur(radius:)` |
| 3D | `.rotation3DEffect()` |

---

## Perbandingan Lengkap

| Fitur | React Native | SwiftUI |
|---|---|---|
| Animated value | `Animated.Value(0)` / `useSharedValue(0)` | `@State var x = 0` (state biasa!) |
| Trigger animasi | `.timing().start()` / `withTiming()` | `withAnimation { x = 1 }` |
| Spring | `Animated.spring()` / `withSpring()` | `withAnimation(.spring) { }` |
| Kurva | `Easing.ease` | `.easeInOut` |
| Interpolasi | `interpolate(input, output)` | Tidak perlu — otomatis |
| Style animasi | `useAnimatedStyle()` | Tidak perlu — modifier reaktif |
| Mount/unmount | `entering={FadeIn}` | `.transition(.opacity)` |
| Shared element | `sharedTransitionTag` | `.matchedGeometryEffect(id:in:)` |
| Loop | `withRepeat(withTiming(...))` | `.repeatForever()` |
| Delay | `withDelay(300, withTiming(...))` | `.delay(0.3)` |
| Layout animation | `LayoutAnimation.configureNext()` | `withAnimation { }` (sama efeknya) |

## Aturan Penting

1. **`withAnimation { }` wrap state change** — tanpa ini, tidak ada animasi
2. **`.transition` butuh conditional rendering** — `if showView { }`, bukan `.opacity(show ? 1 : 0)`
3. **Spring = default terbaik** — Apple merekomendasikan spring untuk hampir semua UI
4. **Jangan over-animate** — animasi harus membantu UX, bukan mengganggu
5. **`.animation(value:)` harus SETELAH modifier** yang mau dianimasi
6. **matchedGeometryEffect: 1 ID = 1 view visible** — jangan duplikat
7. **Transition tanpa `withAnimation` = view muncul/hilang instant** — tidak animated

## Urutan Belajar

1. `BasicAnimationView.swift` — pahami withAnimation vs .animation
2. `SpringAnimationView.swift` — pilih kurva yang tepat
3. `TransitionDemoView.swift` — animasi mount/unmount
4. `MatchedGeometryView.swift` — shared element (advanced)
