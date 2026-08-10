//
//  MatchedGeometryView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo matchedGeometryEffect — shared element transition.
//
// ~ Analog React Native:
//   - react-native-shared-element
//   - react-navigation shared element transitions
//   - Reanimated: sharedTransitionTag / SharedTransition
//
// matchedGeometryEffect membuat 2 view yang BERBEDA di tree terlihat
// seperti satu view yang "berpindah" dengan animasi smooth.
//
// Cara kerja:
//   1. Beri ID yang sama (String) ke 2 view di lokasi berbeda
//   2. Bungkus state change dengan withAnimation
//   3. SwiftUI otomatis animasikan posisi + ukuran dari view A ke view B
//
// Use case nyata:
//   - Tap thumbnail → expand ke fullscreen
//   - Tab bar indicator yang bergerak
//   - Card list → card detail transition
// ============================================================================
struct MatchedGeometryView: View {

    // @Namespace = identifier unik untuk group animasi matched geometry.
    // Setiap pasangan view yang di-match harus pakai namespace yang SAMA.
    // ~ Analog: sharedTransitionTag namespace di Reanimated
    @Namespace private var animation

    // State: apakah view dalam mode expanded atau collapsed
    @State private var isExpanded = false

    // State: tab bar demo
    @State private var selectedTab = 0
    let tabs = ["Home", "Search", "Profile"]

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {

                // ============================================================
                // SECTION 1: Expand/Collapse — thumbnail ke fullscreen
                // ~ Analog: shared element dari list item ke detail screen
                // ============================================================
                GroupBox("Expand/Collapse — shared element") {
                    VStack(spacing: 16) {
                        if isExpanded {
                            // VIEW B (expanded) — ukuran besar
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.blue.gradient)
                                .frame(height: 200)
                                .overlay {
                                    VStack {
                                        Text("Expanded View")
                                            .font(.title2).bold()
                                            .foregroundStyle(.white)
                                        Text("Tap untuk collapse")
                                            .foregroundStyle(.white.opacity(0.7))
                                    }
                                }
                                // matchedGeometryEffect = "view ini SAMA dengan view ber-ID ini"
                                // SwiftUI animasikan transisi posisi + ukuran antara keduanya.
                                // id: String identifier (harus sama di kedua view)
                                // in: namespace (harus sama)
                                .matchedGeometryEffect(id: "box", in: animation)
                                .onTapGesture {
                                    withAnimation(.spring(duration: 0.5, bounce: 0.3)) {
                                        isExpanded = false
                                    }
                                }
                        } else {
                            // VIEW A (collapsed) — ukuran kecil
                            HStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.blue.gradient)
                                    .frame(width: 80, height: 80)
                                    .overlay {
                                        Image(systemName: "photo")
                                            .foregroundStyle(.white)
                                    }
                                    // ID SAMA dengan view expanded → SwiftUI animasikan perpindahan
                                    .matchedGeometryEffect(id: "box", in: animation)
                                    .onTapGesture {
                                        withAnimation(.spring(duration: 0.5, bounce: 0.3)) {
                                            isExpanded = true
                                        }
                                    }

                                VStack(alignment: .leading) {
                                    Text("Thumbnail")
                                        .font(.headline)
                                    Text("Tap untuk expand")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                        }

                        Text("matchedGeometryEffect(id: \"box\", in: animation)")
                            .font(.system(.caption2, design: .monospaced))
                            .foregroundStyle(.secondary)
                    }
                }

                // ============================================================
                // SECTION 2: Tab Bar Indicator — underline yang bergerak
                // Pattern populer: animated indicator mengikuti tab aktif.
                // ============================================================
                GroupBox("Tab indicator — sliding underline") {
                    VStack(spacing: 16) {
                        // Tab bar
                        HStack(spacing: 0) {
                            ForEach(Array(tabs.enumerated()), id: \.offset) { index, tab in
                                VStack(spacing: 6) {
                                    Text(tab)
                                        .font(.subheadline)
                                        .fontWeight(selectedTab == index ? .bold : .regular)
                                        .foregroundStyle(selectedTab == index ? .blue : .secondary)

                                    // Underline — hanya di tab aktif
                                    if selectedTab == index {
                                        // Capsule = indikator bawah
                                        Capsule()
                                            .fill(Color.blue)
                                            .frame(height: 3)
                                            // matchedGeometryEffect membuat capsule "bergerak"
                                            // dari tab sebelumnya ke tab baru
                                            .matchedGeometryEffect(id: "tab_indicator", in: animation)
                                    } else {
                                        // Placeholder transparan — menjaga layout tetap stabil
                                        Capsule()
                                            .fill(Color.clear)
                                            .frame(height: 3)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .contentShape(Rectangle())   // tap area seluruh kolom
                                .onTapGesture {
                                    withAnimation(.spring(duration: 0.3)) {
                                        selectedTab = index
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)

                        // Content berdasarkan tab
                        Text("Konten tab: \(tabs[selectedTab])")
                            .frame(maxWidth: .infinity, minHeight: 60)
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                    }
                }

                // ============================================================
                // SECTION 3: Penjelasan & aturan
                // ============================================================
                GroupBox("Cara kerja & aturan") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("1. Buat @Namespace private var ns")
                        Text("2. Beri .matchedGeometryEffect(id:in:) ke VIEW A")
                        Text("3. Beri ID SAMA ke VIEW B")
                        Text("4. Wrap state change dengan withAnimation { }")
                        Text("5. SwiftUI animasikan posisi + ukuran otomatis")

                        Divider()

                        Text("ATURAN:")
                            .bold()
                        Text("• Hanya 1 view dengan ID yang sama boleh muncul sekaligus")
                        Text("• Pakai if/else untuk toggle antara view A & B")
                        Text("• @Namespace harus di View yang SAMA (bukan lintas file)")
                        Text("• Jangan pakai untuk animasi sederhana — overkill")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("matchedGeometry")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        MatchedGeometryView()
    }
}
