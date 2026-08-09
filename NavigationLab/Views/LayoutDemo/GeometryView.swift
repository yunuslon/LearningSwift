//
//  GeometryView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo GeometryReader + SafeAreaInsets — ukuran layar & safe area.
//
// ~ Analog React Native:
//   - Dimensions.get('window').width/height → GeometryReader geo.size
//   - useSafeAreaInsets()                  → geo.safeAreaInsets
//   - <SafeAreaView>                       → .safeAreaInset() / .ignoresSafeArea()
//
// GeometryReader = view yang menyediakan info ukuran parent-nya.
// PENTING: GeometryReader mengambil SEMUA ruang yang tersedia (seperti flex:1).
// Jangan taruh di tempat yang tidak perlu ukuran — bisa merusak layout.
// ============================================================================
struct GeometryView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // ============================================================
                // SECTION 1: GeometryReader — baca ukuran container
                // ~ Analog: onLayout={(e) => e.nativeEvent.layout.width} di RN
                // ============================================================
                GroupBox("GeometryReader — ukuran container") {
                    // GeometryReader = view yang "membaca" ukuran space yang diberikan parent.
                    // `geo` adalah GeometryProxy — berisi size, safeAreaInsets, frame.
                    GeometryReader { geo in
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Lebar container: \(Int(geo.size.width))pt")
                            Text("Tinggi container: \(Int(geo.size.height))pt")

                            // Buat bar berdasarkan % lebar container
                            // ~ Analog: width: Dimensions.get('window').width * 0.7
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.blue)
                                .frame(width: geo.size.width * 0.7, height: 8)
                            Text("70% lebar container")
                                .font(.caption)
                                .foregroundStyle(.secondary)

                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.green)
                                .frame(width: geo.size.width * 0.4, height: 8)
                            Text("40% lebar container")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    // WAJIB set frame ke GeometryReader — tanpa ini ia expand tak terbatas
                    .frame(height: 160)
                }

                // ============================================================
                // SECTION 2: Screen size via GeometryReader di root
                // ~ Analog: const { width, height } = Dimensions.get('window')
                // ============================================================
                GroupBox("Screen size") {
                    // Cara idiomatik: taruh GeometryReader di background View kosong
                    // supaya tidak merusak layout utama
                    Color.clear
                        .frame(height: 1)
                        .background(
                            GeometryReader { geo in
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Screen: \(Int(geo.size.width)) × \(Int(geo.size.height))")
                                    Text("Safe area top: \(Int(geo.safeAreaInsets.top))pt")
                                    Text("Safe area bottom: \(Int(geo.safeAreaInsets.bottom))pt")
                                }
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                // Frame color.clear agar tidak menambah tinggi
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                            }
                        )
                        .frame(height: 70)
                }

                // ============================================================
                // SECTION 3: Safe Area
                // ~ Analog: useSafeAreaInsets() / <SafeAreaView> di RN
                //
                // Di SwiftUI, view otomatis RESPECTS safe area (tidak overlap notch/home).
                // .ignoresSafeArea() = kebalikan SafeAreaView → izinkan overlap.
                // ============================================================
                GroupBox("Safe Area") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("SwiftUI otomatis menghormati safe area.")
                        Text("Tidak perlu <SafeAreaView> — itu DEFAULT.")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Text(".ignoresSafeArea() = izinkan konten masuk ke safe area")
                            .font(.caption)
                            .foregroundStyle(.orange)

                        Text("Contoh: background warna full screen, image header")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                // ============================================================
                // SECTION 4: .safeAreaInset() — tambah konten di safe area
                // ~ Analog: bottom tab bar atau floating button di RN
                // ============================================================
                GroupBox(".safeAreaInset — floating footer") {
                    Text("Taruh .safeAreaInset(edge: .bottom) di View utama untuk floating bar:")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    // Contoh: floating button di bawah (seperti FAB di RN)
                    Text("ContentView()\n  .safeAreaInset(edge: .bottom) {\n    FloatingButton()\n  }")
                        .font(.system(.caption, design: .monospaced))
                        .padding(8)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                }
            }
            .padding()
        }
        .navigationTitle("Geometry & SafeArea")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        GeometryView()
    }
}
