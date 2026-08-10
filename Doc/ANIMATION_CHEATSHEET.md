# Animation Cheatsheet — SwiftUI untuk Developer React Native

Ringkasan 1 halaman. Detail lengkap: lihat [ANIMATION_README.md](./ANIMATION_README.md).

## Mapping Cepat

| React Native / Reanimated | SwiftUI |
|---|---|
| `Animated.Value(0)` / `useSharedValue` | `@State var x = 0` (state biasa) |
| `Animated.timing().start()` / `withTiming` | `withAnimation { state = value }` |
| `Animated.spring()` / `withSpring` | `withAnimation(.spring) { }` |
| `Easing.ease` | `.easeInOut` |
| `interpolate(input, output)` | Tidak perlu — otomatis |
| `useAnimatedStyle` | Tidak perlu — modifier reaktif |
| `entering={FadeIn}` | `.transition(.opacity)` |
| `entering={SlideInLeft}` | `.transition(.slide)` |
| `entering={ZoomIn}` | `.transition(.scale)` |
| `sharedTransitionTag` | `.matchedGeometryEffect(id:in:)` |
| `withRepeat` | `.repeatForever()` |
| `withDelay(300, ...)` | `.delay(0.3)` |
| `LayoutAnimation.configureNext()` | `withAnimation { }` |

## withAnimation (explicit)

```swift
// Animate state change — SEMUA view yang depend otomatis animated
withAnimation(.spring(duration: 0.5)) {
    isExpanded.toggle()
}

// Kurva lain
withAnimation(.easeInOut(duration: 0.3)) { offset = 100 }
withAnimation(.bouncy) { scale = 1.5 }
```

## .animation (implicit)

```swift
// SELALU animate setiap kali value berubah
Circle()
    .offset(x: offsetX)
    .animation(.spring, value: offsetX)
```

## Timing Curves

```swift
.linear(duration: 1)       // konstan
.easeIn(duration: 0.5)     // mulai lambat
.easeOut(duration: 0.5)    // akhir lambat
.easeInOut(duration: 0.5)  // lambat-cepat-lambat
.spring()                   // bounce default (REKOMENDASI)
.bouncy                     // bounce tinggi
.smooth                     // tanpa bounce
.snappy                     // cepat responsif
```

## Custom Spring

```swift
.spring(duration: 0.6, bounce: 0.3)          // duration + bounce
.spring(response: 0.5, dampingFraction: 0.6)  // response + damping
```

## Modifier Animasi

```swift
.delay(0.3)                         // tunggu 0.3s
.speed(2)                           // 2x cepat
.repeatCount(3)                     // ulangi 3x
.repeatForever(autoreverses: true)  // loop infinite
```

## Transition (masuk/keluar)

```swift
if showView {
    Text("Hello")
        .transition(.opacity)       // fade
        .transition(.slide)         // geser horizontal
        .transition(.scale)         // zoom
        .transition(.move(edge: .bottom))  // dari bawah
        .transition(.move(edge: .top).combined(with: .opacity))  // gabungan
        .transition(.asymmetric(    // beda masuk/keluar
            insertion: .move(edge: .leading),
            removal: .move(edge: .trailing)
        ))
}
// WAJIB: withAnimation { showView.toggle() }
```

## matchedGeometryEffect (shared element)

```swift
@Namespace private var ns

if isExpanded {
    BigView().matchedGeometryEffect(id: "hero", in: ns)
} else {
    SmallView().matchedGeometryEffect(id: "hero", in: ns)
}

Button("Toggle") { withAnimation(.spring) { isExpanded.toggle() } }
```

## Animatable Properties

| Property | Modifier |
|---|---|
| Posisi | `.offset(x:y:)` |
| Ukuran | `.frame()` / `.scaleEffect()` |
| Rotasi | `.rotationEffect(.degrees())` |
| Opacity | `.opacity()` |
| Warna | `.foregroundStyle()` / `.background()` |
| Corner | `.cornerRadius()` |
| Shadow | `.shadow(radius:)` |
| Blur | `.blur(radius:)` |

## Kapan Pakai Apa

| Situasi | Gunakan |
|---|---|
| Tap → ubah UI | `withAnimation { state = x }` |
| Slider/drag (continuous) | `.animation(.spring, value: x)` |
| View muncul/hilang | `.transition(...)` + `if` |
| Thumbnail → fullscreen | `.matchedGeometryEffect` |
| Pulse/loading loop | `.repeatForever()` |
| Staggered animation | `.delay(0.1 * index)` |

## Aturan Penting

1. `withAnimation` wrap state change — tanpa ini = instant
2. `.transition` butuh `if` (conditional), bukan opacity manual
3. Spring = pilihan terbaik untuk hampir semua UI
4. matchedGeometryEffect: 1 ID = max 1 view visible
5. `.animation(value:)` harus SETELAH modifier yang dianimasi
6. Jangan over-animate — bantu UX, bukan ganggu
