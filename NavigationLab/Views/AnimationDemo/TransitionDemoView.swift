//
//  TransitionDemoView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo .transition — animasi saat view MASUK / KELUAR dari hierarki.
//
// ~ Analog React Native:
//   - Animated fadeIn/fadeOut saat component mount/unmount
//   - LayoutAnimation pada conditional rendering
//   - Reanimated: entering/exiting animations (FadeIn, SlideInLeft, etc)
//
// PERBEDAAN dari .animation:
//   - .animation = animasi PERUBAHAN properti (opacity berubah, posisi berubah)
//   - .transition = animasi saat view DITAMBAHKAN atau DIHAPUS dari tree
//
// Transition hanya bekerja di dalam `withAnimation { }` atau `.animation(value:)`
// — tanpa itu, view langsung muncul/hilang tanpa animasi.
// ============================================================================
struct TransitionDemoView: View {

    // State yang mengontrol visibility view
    @State private var showBox = false
    @State private var showSlide = false
    @State private var showScale = false
    @State private var showCombined = false
    @State private var showAsymmetric = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // ============================================================
                // SECTION 1: .opacity — fade in/out
                // ~ Analog: FadeIn / FadeOut di Reanimated
                // ============================================================
                GroupBox(".transition(.opacity) — fade") {
                    VStack(spacing: 12) {
                        Button(showBox ? "Sembunyikan" : "Tampilkan") {
                            // withAnimation WAJIB agar transition bekerja
                            withAnimation(.easeInOut(duration: 0.4)) {
                                showBox.toggle()
                            }
                        }
                        .buttonStyle(.bordered)

                        // `if` = conditional rendering.
                        // Saat state berubah di dalam withAnimation:
                        //   true → view INSERT dengan transition
                        //   false → view REMOVE dengan transition
                        if showBox {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.blue)
                                .frame(height: 80)
                                .overlay { Text("Fade").foregroundStyle(.white) }
                                // .transition = animasi INSERT/REMOVE
                                .transition(.opacity)
                        }
                    }
                }

                // ============================================================
                // SECTION 2: .slide — geser masuk/keluar
                // ~ Analog: SlideInLeft / SlideOutRight di Reanimated
                // ============================================================
                GroupBox(".transition(.slide) — geser") {
                    VStack(spacing: 12) {
                        Button(showSlide ? "Sembunyikan" : "Tampilkan") {
                            withAnimation(.spring(duration: 0.4)) {
                                showSlide.toggle()
                            }
                        }
                        .buttonStyle(.bordered)

                        if showSlide {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.green)
                                .frame(height: 80)
                                .overlay { Text("Slide").foregroundStyle(.white) }
                                // .slide = masuk dari kiri, keluar ke kiri
                                .transition(.slide)
                        }
                    }
                }

                // ============================================================
                // SECTION 3: .scale — zoom in/out
                // ~ Analog: ZoomIn / ZoomOut di Reanimated
                // ============================================================
                GroupBox(".transition(.scale) — zoom") {
                    VStack(spacing: 12) {
                        Button(showScale ? "Sembunyikan" : "Tampilkan") {
                            withAnimation(.spring(duration: 0.4, bounce: 0.4)) {
                                showScale.toggle()
                            }
                        }
                        .buttonStyle(.bordered)

                        if showScale {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.orange)
                                .frame(height: 80)
                                .overlay { Text("Scale").foregroundStyle(.white) }
                                // .scale = mulai dari titik kecil / menghilang ke titik kecil
                                .transition(.scale)
                        }
                    }
                }

                // ============================================================
                // SECTION 4: .combined — gabungan beberapa transition
                // ~ Analog: FadeIn + SlideInUp di Reanimated (combinedTransition)
                // ============================================================
                GroupBox(".combined — gabungan") {
                    VStack(spacing: 12) {
                        Button(showCombined ? "Sembunyikan" : "Tampilkan") {
                            withAnimation(.spring(duration: 0.5)) {
                                showCombined.toggle()
                            }
                        }
                        .buttonStyle(.bordered)

                        if showCombined {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.purple)
                                .frame(height: 80)
                                .overlay { Text("Combined").foregroundStyle(.white) }
                                // .move(edge:) = slide dari edge tertentu
                                // .combined(with:) = gabung 2 transition
                                .transition(
                                    .move(edge: .bottom)
                                    .combined(with: .opacity)
                                )
                        }

                        Text(".move(edge: .bottom).combined(with: .opacity)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                // ============================================================
                // SECTION 5: .asymmetric — beda animasi masuk vs keluar
                // ~ Analog: entering: FadeInUp, exiting: FadeOutDown (Reanimated)
                // ============================================================
                GroupBox(".asymmetric — beda masuk/keluar") {
                    VStack(spacing: 12) {
                        Button(showAsymmetric ? "Sembunyikan" : "Tampilkan") {
                            withAnimation(.spring(duration: 0.5)) {
                                showAsymmetric.toggle()
                            }
                        }
                        .buttonStyle(.bordered)

                        if showAsymmetric {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.red)
                                .frame(height: 80)
                                .overlay { Text("Asymmetric").foregroundStyle(.white) }
                                // .asymmetric = beda animasi INSERT vs REMOVE
                                // insertion: animasi saat MUNCUL
                                // removal: animasi saat HILANG
                                .transition(.asymmetric(
                                    insertion: .move(edge: .leading).combined(with: .opacity),
                                    removal: .move(edge: .trailing).combined(with: .opacity)
                                ))
                        }

                        Text("Masuk dari kiri, keluar ke kanan")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                // ============================================================
                // SECTION 6: Daftar transition built-in
                // ============================================================
                GroupBox("Transition built-in") {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("• .opacity — fade in/out")
                        Text("• .slide — geser horizontal")
                        Text("• .scale — zoom in/out")
                        Text("• .move(edge: .top/bottom/leading/trailing)")
                        Text("• .combined(with:) — gabung 2+")
                        Text("• .asymmetric(insertion:removal:) — beda masuk/keluar")
                        Text("• .push(from: .edge) — push + fade")
                        Text("• .identity — tanpa animasi (untuk debugging)")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("Transition")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        TransitionDemoView()
    }
}
