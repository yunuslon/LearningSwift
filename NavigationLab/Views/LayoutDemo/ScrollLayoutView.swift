//
//  ScrollLayoutView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo ScrollView + LazyVStack/LazyHStack — scrollable content.
//
// ~ Analog React Native:
//   - <ScrollView>          → ScrollView (vertikal/horizontal)
//   - <FlatList>            → ScrollView + LazyVStack (lazy rendering)
//   - horizontal ScrollView → ScrollView(.horizontal)
//
// KAPAN pakai apa:
//   - List         = data banyak + baked-in swipe/edit (sudah dipelajari)
//   - LazyVStack   = data banyak tapi butuh custom layout
//   - VStack biasa = data SEDIKIT (tidak lazy, semua di-render sekaligus)
// ============================================================================
struct ScrollLayoutView: View {

    let items = Array(1...30).map { "Item \($0)" }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // ============================================================
                // SECTION 1: LazyVStack vs VStack biasa
                // ~ Analog: FlatList (lazy) vs ScrollView + map (eager) di RN
                // ============================================================
                GroupBox("LazyVStack — hanya render yang visible") {
                    Text("30 item — hanya item yang tampil di layar yang di-render.")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    // LazyVStack = item hanya di-instantiate saat muncul di layar.
                    // ~ Analog: FlatList (virtual rendering) di RN
                    LazyVStack(spacing: 4) {
                        ForEach(items.prefix(10), id: \.self) { item in
                            HStack {
                                Text(item)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                            .background(Color(.systemGray6))
                            .cornerRadius(8)
                        }
                    }
                }

                // ============================================================
                // SECTION 2: ScrollView horizontal
                // ~ Analog: <ScrollView horizontal> di RN
                // ============================================================
                GroupBox("ScrollView(.horizontal) — horizontal scroll") {
                    // .horizontal = scroll ke kiri/kanan
                    // showsIndicators: false = sembunyikan scrollbar
                    ScrollView(.horizontal, showsIndicators: false) {
                        // LazyHStack = horizontal lazy stack
                        LazyHStack(spacing: 12) {
                            ForEach(items.prefix(15), id: \.self) { item in
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.blue.opacity(0.2))
                                    .frame(width: 100, height: 100)
                                    .overlay {
                                        VStack {
                                            Image(systemName: "photo")
                                            Text(item)
                                                .font(.caption)
                                        }
                                    }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .frame(height: 120)

                    Text("~ Analog: <ScrollView horizontal showsHorizontalScrollIndicator={false}>")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                // ============================================================
                // SECTION 3: ScrollView axis both (horizontal + vertical)
                // ============================================================
                GroupBox("ScrollView([.horizontal, .vertical])") {
                    ScrollView([.horizontal, .vertical]) {
                        // Grid yang lebih lebar dari layar
                        LazyVStack(spacing: 4) {
                            ForEach(0..<5) { row in
                                HStack(spacing: 4) {
                                    ForEach(0..<8) { col in
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color.green.opacity(0.3))
                                            .frame(width: 70, height: 40)
                                            .overlay {
                                                Text("\(row),\(col)")
                                                    .font(.caption2)
                                            }
                                    }
                                }
                            }
                        }
                    }
                    .frame(height: 200)
                }

                // ============================================================
                // SECTION 4: scrollTo — programmatic scroll
                // ~ Analog: FlatList.scrollToOffset / scrollToIndex di RN
                // ============================================================
                GroupBox("ScrollViewReader — scrollTo (programmatic)") {
                    Text("Bungkus ScrollView dengan ScrollViewReader untuk scroll programmatic:")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Text("""
                    ScrollViewReader { proxy in
                        ScrollView {
                            ForEach(items) { item in
                                Text(item).id(item.id)  // butuh .id()
                            }
                        }
                        Button("Scroll to top") {
                            proxy.scrollTo(items[0].id)
                        }
                    }
                    """)
                    .font(.system(.caption2, design: .monospaced))
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
            }
            .padding()
        }
        .navigationTitle("Scroll Layout")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        ScrollLayoutView()
    }
}
