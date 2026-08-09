//
//  OverlayBackgroundView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo .overlay, .background, ZStack — layering di SwiftUI.
//
// ~ Analog React Native:
//   - .overlay  → <View style={{ position: 'absolute' }}> DI ATAS view
//   - .background → <View style={{ position: 'absolute', zIndex: -1 }}> DI BAWAH
//   - ZStack    → eksplisit overlap seperti <View> + position: 'absolute'
//
// Perbedaan ketiganya:
//   - .overlay    = attach DI ATAS, ukuran = ukuran view yang di-overlay
//   - .background = attach DI BAWAH, ukuran = ukuran view utama
//   - ZStack      = overlap eksplisit, child bisa ukuran bebas
// ============================================================================
struct OverlayBackgroundView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // ============================================================
                // SECTION 1: .overlay — taruh view DI ATAS
                // ~ Analog: position: 'absolute' dengan zIndex tinggi di RN
                // ============================================================
                GroupBox(".overlay — taruh view di ATAS") {

                    // Badge notification — icon dengan angka di pojok
                    Image(systemName: "bell.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(.blue)
                        .overlay(alignment: .topTrailing) {
                            // Badge merah di pojok kanan atas
                            Circle()
                                .fill(Color.red)
                                .frame(width: 20, height: 20)
                                .overlay {
                                    Text("3")
                                        .font(.caption2)
                                        .foregroundStyle(.white)
                                        .bold()
                                }
                                // Geser sedikit keluar dari icon
                                .offset(x: 6, y: -6)
                        }
                        .padding()

                    // Caption di atas gambar
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.blue.opacity(0.3))
                        .frame(height: 100)
                        .overlay(alignment: .bottom) {
                            // Gradient + teks di bawah gambar
                            Text("Caption di bawah")
                                .font(.caption)
                                .foregroundStyle(.white)
                                .padding(8)
                                .frame(maxWidth: .infinity)
                                .background(
                                    LinearGradient(
                                        colors: [.clear, .black.opacity(0.6)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                    Text("overlay(alignment:) = position absolute di RN")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                // ============================================================
                // SECTION 2: .background — taruh view DI BELAKANG
                // ~ Analog: backgroundColor atau View dengan zIndex rendah di RN
                // ============================================================
                GroupBox(".background — taruh view di BELAKANG") {

                    // Background warna sederhana
                    Text("Background warna")
                        .font(.headline)
                        .padding(12)
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(8)

                    // Background shape
                    Text("Background dengan RoundedRectangle")
                        .font(.headline)
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.green.opacity(0.2))
                                .stroke(Color.green, lineWidth: 1)
                        )

                    // Background dengan gradient
                    Text("Background gradient")
                        .font(.headline)
                        .padding(12)
                        .background(
                            LinearGradient(
                                colors: [.purple.opacity(0.3), .blue.opacity(0.3)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                            .cornerRadius(8)
                        )
                }

                // ============================================================
                // SECTION 3: ZStack — overlap eksplisit
                // ~ Analog: View + children position: 'absolute' di RN
                //
                // Bedanya dengan overlay/background:
                //   - ZStack = semua child di-layout bersama, ukuran bebas
                //   - overlay/background = child ikut ukuran parent
                // ============================================================
                GroupBox("ZStack — overlap eksplisit") {

                    ZStack {
                        // Layer 1 (paling belakang)
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.blue.opacity(0.1))
                            .frame(height: 140)

                        // Layer 2 (tengah)
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.blue.opacity(0.2))
                            .frame(width: 200, height: 100)

                        // Layer 3 (paling depan)
                        VStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .foregroundStyle(.orange)
                            Text("Di atas semua layer")
                                .font(.caption)
                                .bold()
                        }
                    }

                    Text("ZStack: child pertama = paling belakang")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                // ============================================================
                // SECTION 4: .offset — geser posisi tanpa mempengaruhi layout
                // ~ Analog: transform: [{ translateX: x }, { translateY: y }] di RN
                // ============================================================
                GroupBox(".offset — geser posisi") {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.gray.opacity(0.1))
                            .frame(height: 80)

                        // .offset(x:y:) = geser dari posisi normal
                        // TIDAK mempengaruhi layout (ruang tetap dihitung dari posisi asli)
                        Text("offset(x: 20, y: -10)")
                            .padding(8)
                            .background(Color.orange.opacity(0.3))
                            .cornerRadius(8)
                            .offset(x: 20, y: -10)
                    }

                    Text(".offset = transform translate di RN, tidak ubah layout flow")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("Overlay & Background")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        OverlayBackgroundView()
    }
}
