//
//  BasicAnimationView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo withAnimation & .animation — dasar animasi di SwiftUI.
//
// ~ Analog React Native:
//   - Animated.timing(value, { toValue, duration }).start()
//   - LayoutAnimation.configureNext(LayoutAnimation.Presets.easeInEaseOut)
//   - Reanimated: withTiming(toValue, { duration })
//
// SwiftUI ada 2 cara animasi:
//   1. EXPLICIT: `withAnimation { state = newValue }`
//      → kamu pilih KAPAN animasi terjadi (seperti Animated.start())
//   2. IMPLICIT: `.animation(.default, value: state)`
//      → SETIAP kali `state` berubah, otomatis animasi (seperti LayoutAnimation)
//
// Keduanya DEKLARATIF — tidak perlu manual interpolate nilai.
// Cukup ubah state → SwiftUI otomatis animasikan perbedaan visual.
// ============================================================================
struct BasicAnimationView: View {

    // --- State yang akan dianimasi ---
    @State private var isScaled = false
    @State private var rotation: Double = 0
    @State private var offsetX: CGFloat = 0
    @State private var opacity: Double = 1.0
    @State private var bgColor: Color = .blue

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {

                // ============================================================
                // SECTION 1: withAnimation — EXPLICIT animation
                // ~ Analog: Animated.timing().start() / withTiming()
                //
                // Kamu PILIH kapan animasi terjadi — wrap state change di dalam
                // withAnimation { }. Hanya perubahan di dalam block yang dianimasi.
                // ============================================================
                GroupBox("withAnimation — explicit") {
                    VStack(spacing: 16) {
                        // View yang berubah berdasarkan state
                        RoundedRectangle(cornerRadius: 16)
                            .fill(bgColor)
                            .frame(width: isScaled ? 200 : 100, height: isScaled ? 200 : 100)
                            // .scaleEffect = transform: [{ scale: x }] di RN
                            .rotationEffect(.degrees(rotation))

                        HStack(spacing: 12) {
                            Button("Scale") {
                                // withAnimation = "animasikan perubahan state ini"
                                // .easeInOut = kurva animasi (percepatan/perlambatan)
                                // ~ Analog: Animated.timing(val, { toValue, easing: Easing.inOut })
                                withAnimation(.easeInOut(duration: 0.5)) {
                                    isScaled.toggle()
                                }
                            }
                            .buttonStyle(.bordered)

                            Button("Rotate") {
                                // .spring() = animasi dengan bounce (seperti Animated.spring)
                                withAnimation(.spring(duration: 0.6, bounce: 0.3)) {
                                    rotation += 90
                                }
                            }
                            .buttonStyle(.bordered)

                            Button("Color") {
                                withAnimation(.easeIn(duration: 0.3)) {
                                    bgColor = bgColor == .blue ? .orange : .blue
                                }
                            }
                            .buttonStyle(.bordered)
                        }

                        Text("withAnimation { state = value }")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }

                // ============================================================
                // SECTION 2: .animation — IMPLICIT animation
                // ~ Analog: LayoutAnimation.configureNext() di RN
                //
                // Setiap kali `value` berubah, modifier di atasnya otomatis animasi.
                // Tidak perlu withAnimation {} — OTOMATIS.
                // ============================================================
                GroupBox(".animation — implicit") {
                    VStack(spacing: 16) {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 50, height: 50)
                            // .offset = transform: [{ translateX }] di RN
                            .offset(x: offsetX)
                            // .animation = setiap kali offsetX berubah, animasikan
                            // SEMUA modifier di atas baris ini.
                            // `value:` = state yang di-observe (trigger animasi).
                            .animation(.easeInOut(duration: 0.4), value: offsetX)

                        HStack(spacing: 12) {
                            Button("← Kiri") {
                                // TANPA withAnimation — .animation modifier handle sendiri
                                offsetX = -100
                            }
                            .buttonStyle(.bordered)

                            Button("Tengah") { offsetX = 0 }
                                .buttonStyle(.bordered)

                            Button("Kanan →") { offsetX = 100 }
                                .buttonStyle(.bordered)
                        }

                        Text(".animation(.easeInOut, value: state)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }

                // ============================================================
                // SECTION 3: Opacity & visibility animation
                // ~ Analog: Animated.timing opacity 0→1 / fadeIn di RN
                // ============================================================
                GroupBox("Opacity animation") {
                    VStack(spacing: 16) {
                        Text("Fade me!")
                            .font(.title)
                            .opacity(opacity)
                            .animation(.easeInOut(duration: 0.5), value: opacity)

                        Slider(value: $opacity, in: 0...1)

                        HStack {
                            Button("Fade Out") {
                                withAnimation { opacity = 0 }
                            }
                            .buttonStyle(.bordered)
                            Button("Fade In") {
                                withAnimation { opacity = 1 }
                            }
                            .buttonStyle(.bordered)
                        }

                        Text("~ Analog: Animated.timing(opacity, { toValue: 0 })")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                // ============================================================
                // SECTION 4: Perbedaan explicit vs implicit
                // ============================================================
                GroupBox("Kapan pakai mana?") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("withAnimation (explicit):")
                            .font(.caption).bold()
                        Text("• Kontrol KAPAN animasi terjadi")
                        Text("• Bisa pilih state mana yang dianimasi")
                        Text("• Bisa beda animasi per aksi")

                        Divider()

                        Text(".animation (implicit):")
                            .font(.caption).bold()
                        Text("• SELALU animasi saat value berubah")
                        Text("• Lebih ringkas untuk animasi yang selalu aktif")
                        Text("• Attach ke view spesifik")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("Basic Animation")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        BasicAnimationView()
    }
}
