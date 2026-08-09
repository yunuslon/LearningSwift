//
//  GridView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo LazyVGrid + GridItem — multi-column layout di SwiftUI.
//
// ~ Analog React Native:
//   <FlatList numColumns={3} data={items} renderItem={...} />
//
// LazyVGrid = vertical scrolling grid, hanya render item yang VISIBLE
// (sama seperti FlatList yang lazy).
//
// GridItem menentukan UKURAN tiap kolom:
//   .flexible()    = kolom sama rata (paling mirip numColumns RN)
//   .fixed(width)  = kolom lebar pasti
//   .adaptive(min) = auto-fit (isi sebanyak mungkin kolom per baris)
// ============================================================================
struct GridView: View {

    // Data dummy untuk demo
    let items = Array(1...20).map { "Item \($0)" }
    let colors: [Color] = [.blue, .green, .orange, .purple, .red, .teal]

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {

                // ============================================================
                // SECTION 1: .flexible() — kolom sama rata
                // ~ Analog: FlatList numColumns={3} (setiap kolom sama lebar)
                // ============================================================
                VStack(alignment: .leading, spacing: 8) {
                    Text("GridItem(.flexible()) — 3 kolom")
                        .font(.headline)
                        .padding(.horizontal)

                    // columns = array berisi spesifikasi tiap kolom
                    // 3 kolom sama rata = 3x GridItem(.flexible())
                    // Array(repeating:count:) = shortcut daripada tulis 3x manual
                    LazyVGrid(
                        columns: Array(
                            repeating: GridItem(.flexible()),
                            count: 3
                        ),
                        spacing: 8
                    ) {
                        ForEach(
                            Array(items.prefix(9).enumerated()),
                            id: \.offset
                        ) { i, item in
                            RoundedRectangle(cornerRadius: 8)
                                .fill(colors[i % colors.count].opacity(0.3))
                                .frame(height: 60)
                                .overlay { Text(item).font(.caption) }
                        }
                    }
                    .padding(.horizontal)
                }

                Divider()

                // ============================================================
                // SECTION 2: .fixed() — kolom lebar pasti
                // ~ Analog: kolom dengan lebar fixed dalam FlatList custom
                // ============================================================
                VStack(alignment: .leading, spacing: 8) {
                    Text("GridItem(.fixed(80)) — lebar pasti 80pt")
                        .font(.headline)
                        .padding(.horizontal)

                    LazyVGrid(
                        columns: [
                            GridItem(.fixed(80)),  // kolom 1: selalu 80pt
                            GridItem(.flexible()),  // kolom 2: sisa ruang
                            GridItem(.fixed(60)),  // kolom 3: selalu 60pt
                        ],
                        spacing: 8
                    ) {
                        ForEach(
                            Array(items.prefix(9).enumerated()),
                            id: \.offset
                        ) { i, item in
                            RoundedRectangle(cornerRadius: 8)
                                .fill(colors[i % colors.count].opacity(0.3))
                                .frame(height: 60)
                                .overlay { Text(item).font(.caption) }
                        }
                    }
                    .padding(.horizontal)
                }

                Divider()

                // ============================================================
                // SECTION 3: .adaptive() — auto-fit (kolom sebanyak mungkin)
                // ~ Analog: CSS grid auto-fill / minmax
                // Tidak ada analog langsung di RN — pakai logika kalkulasi manual.
                // adaptive: isi sebanyak kolom yang muat dengan lebar minimum ini
                // ============================================================
                VStack(alignment: .leading, spacing: 8) {
                    Text("GridItem(.adaptive(minimum: 80)) — auto-fit")
                        .font(.headline)
                        .padding(.horizontal)
                    Text("Putar layar → kolom bertambah otomatis")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)

                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: 80))],
                        spacing: 8
                    ) {
                        ForEach(
                            Array(items.prefix(12).enumerated()),
                            id: \.offset
                        ) { i, item in
                            RoundedRectangle(cornerRadius: 8)
                                .fill(colors[i % colors.count].opacity(0.3))
                                .frame(height: 60)
                                .overlay { Text(item).font(.caption) }
                        }
                    }
                    .padding(.horizontal)
                }

                Divider()

                // ============================================================
                // SECTION 4: Spacing — spacing antar item dan baris
                // ============================================================
                VStack(alignment: .leading, spacing: 8) {
                    Text("spacing — jarak antar kolom & baris")
                        .font(.headline)
                        .padding(.horizontal)

                    LazyVGrid(
                        columns: Array(
                            repeating: GridItem(.flexible(), spacing: 4),
                            count: 4
                        ),
                        spacing: 16  // jarak antar BARIS
                            // GridItem spacing = jarak antar KOLOM
                    ) {
                        ForEach(
                            Array(items.prefix(8).enumerated()),
                            id: \.offset
                        ) { i, item in
                            RoundedRectangle(cornerRadius: 6)
                                .fill(colors[i % colors.count].opacity(0.4))
                                .frame(height: 50)
                                .overlay { Text(item).font(.caption2) }
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("Grid Layout")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        GridView()
    }
}
