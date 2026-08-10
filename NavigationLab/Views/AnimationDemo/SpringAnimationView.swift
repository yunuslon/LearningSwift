//
//  SpringAnimationView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo Spring & Timing Curves — jenis-jenis animasi di SwiftUI.
//
// ~ Analog React Native:
//   - Animated.spring() → .spring()
//   - Animated.timing({ easing: Easing.linear }) → .linear
//   - Animated.timing({ easing: Easing.ease }) → .easeInOut
//   - Reanimated: withSpring(toValue, { damping, stiffness })
//
// SwiftUI menyediakan kurva animasi built-in:
//   - .linear        = kecepatan konstan (jarang dipakai)
//   - .easeIn        = mulai lambat, akhir cepat
//   - .easeOut       = mulai cepat, akhir lambat
//   - .easeInOut     = lambat-cepat-lambat (paling natural)
//   - .spring()      = bounce/fedback fisik (PALING direkomendasikan Apple)
//   - .bouncy        = spring dengan bounce tinggi
//   - .smooth        = spring tanpa bounce (halus)
//   - .snappy        = spring cepat dan responsif
// ============================================================================
struct SpringAnimationView: View {

    // State untuk demo berbagai curve
    @State private var moveLinear = false
    @State private var moveEaseIn = false
    @State private var moveEaseOut = false
    @State private var moveEaseInOut = false
    @State private var moveSpring = false
    @State private var moveBouncy = false
    @State private var moveSmooth = false
    @State private var moveSnappy = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // ============================================================
                // SECTION 1: Timing Curves Comparison
                // Tap "Animasi!" untuk melihat perbedaan kurva sekaligus.
                // ============================================================
                GroupBox("Timing Curves — comparison") {
                    VStack(spacing: 8) {
                        curveRow("linear", isActive: $moveLinear)
                        curveRow("easeIn", isActive: $moveEaseIn)
                        curveRow("easeOut", isActive: $moveEaseOut)
                        curveRow("easeInOut", isActive: $moveEaseInOut)
                    }

                    Button("Animasi Semua!") {
                        withAnimation(.linear(duration: 1)) { moveLinear.toggle() }
                        withAnimation(.easeIn(duration: 1)) { moveEaseIn.toggle() }
                        withAnimation(.easeOut(duration: 1)) { moveEaseOut.toggle() }
                        withAnimation(.easeInOut(duration: 1)) { moveEaseInOut.toggle() }
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.top, 8)

                    Text("Perhatikan perbedaan percepatan tiap kurva")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                // ============================================================
                // SECTION 2: Spring Presets
                // Apple merekomendasikan spring untuk HAMPIR semua animasi UI.
                // ============================================================
                GroupBox("Spring Presets — rekomendasi Apple") {
                    VStack(spacing: 8) {
                        springRow("spring()", isActive: $moveSpring)
                        springRow("bouncy", isActive: $moveBouncy)
                        springRow("smooth", isActive: $moveSmooth)
                        springRow("snappy", isActive: $moveSnappy)
                    }

                    Button("Animasi Semua!") {
                        withAnimation(.spring(duration: 0.6, bounce: 0.3)) { moveSpring.toggle() }
                        withAnimation(.bouncy) { moveBouncy.toggle() }
                        withAnimation(.smooth) { moveSmooth.toggle() }
                        withAnimation(.snappy) { moveSnappy.toggle() }
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.top, 8)
                }

                // ============================================================
                // SECTION 3: Custom Spring Parameters
                // ============================================================
                GroupBox("Custom spring parameters") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(".spring(duration: 0.6, bounce: 0.3)")
                            .font(.system(.caption, design: .monospaced))
                        Text("• duration = berapa lama (detik)")
                        Text("• bounce = 0 (no bounce) → 1 (max bounce)")

                        Divider()

                        Text(".spring(response: 0.5, dampingFraction: 0.6)")
                            .font(.system(.caption, design: .monospaced))
                        Text("• response = seberapa cepat merespon")
                        Text("• dampingFraction = 0 (infinite bounce) → 1 (no bounce)")

                        Divider()

                        Text("Rekomendasi: pakai .spring() / .bouncy / .snappy")
                        Text("Kustom hanya kalau preset tidak cocok")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                // ============================================================
                // SECTION 4: Repeat & Delay
                // ~ Analog: Animated.loop / Animated.delay di RN
                // ============================================================
                GroupBox("Repeat & Delay") {
                    VStack(spacing: 12) {
                        // repeatForever = loop tak terbatas
                        // ~ Analog: Animated.loop(Animated.timing(...))
                        Circle()
                            .fill(Color.orange)
                            .frame(width: 30, height: 30)
                            .scaleEffect(moveSpring ? 1.5 : 1.0)
                            .animation(
                                .easeInOut(duration: 0.8).repeatForever(autoreverses: true),
                                value: moveSpring
                            )

                        Text(".repeatForever(autoreverses: true) = infinite pulse")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Divider()

                        Text(".delay(0.5) = tunggu 0.5 detik sebelum mulai")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(".speed(2) = 2x lebih cepat dari normal")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Spring & Curves")
        .navigationBarTitleDisplayMode(.inline)
    }

    // Helper: baris visual untuk timing curve
    @ViewBuilder
    private func curveRow(_ name: String, isActive: Binding<Bool>) -> some View {
        HStack {
            Text(name)
                .font(.caption)
                .frame(width: 70, alignment: .leading)
            Circle()
                .fill(Color.blue)
                .frame(width: 20, height: 20)
                .offset(x: isActive.wrappedValue ? 120 : 0)
            Spacer()
        }
        .frame(height: 30)
    }

    // Helper: baris visual untuk spring
    @ViewBuilder
    private func springRow(_ name: String, isActive: Binding<Bool>) -> some View {
        HStack {
            Text(name)
                .font(.caption)
                .frame(width: 70, alignment: .leading)
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.green)
                .frame(width: 20, height: 20)
                .offset(x: isActive.wrappedValue ? 120 : 0)
            Spacer()
        }
        .frame(height: 30)
    }
}

#Preview {
    NavigationStack {
        SpringAnimationView()
    }
}
