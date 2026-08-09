//
//  StacksView..swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo VStack, HStack, ZStack — layout primitif utama di SwiftUI.
//
// Di React Native, layout pakai Flexbox:
//   - flexDirection: 'column' → VStack
//   - flexDirection: 'row'    → HStack
//   - position: 'absolute' / overlap → ZStack / .overlay
//
// Di SwiftUI TIDAK ada Flexbox — ada container khusus per arah.
// Tapi konsepnya sama: susun child secara vertikal, horizontal, atau overlap.
// ============================================================================
struct StacksView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // ============================================================
                // SECTION 1: VStack
                // ~ Analog: flexDirection: 'column' (default di RN)
                // ============================================================
                GroupBox("VStack — flexDirection: 'column'") {
                    // VStack(alignment:spacing:)
                    // alignment = alignItems di RN (.leading/.center/.trailing)
                    // spacing   = gap di RN (jarak antar child)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Item 1")
                        Text("Item 2")
                        Text("Item 3")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Divider()

                    // Alignment comparison
                    HStack(spacing: 16) {
                        // .leading = alignItems: 'flex-start'
                        VStack(alignment: .leading) {
                            Text("leading")
                                .font(.caption2).foregroundStyle(.secondary)
                            RoundedRectangle(cornerRadius: 4).frame(width: 60, height: 4).foregroundStyle(.blue)
                            RoundedRectangle(cornerRadius: 4).frame(width: 40, height: 4).foregroundStyle(.blue)
                            RoundedRectangle(cornerRadius: 4).frame(width: 80, height: 4).foregroundStyle(.blue)
                        }
                        // .center = alignItems: 'center'
                        VStack(alignment: .center) {
                            Text("center")
                                .font(.caption2).foregroundStyle(.secondary)
                            RoundedRectangle(cornerRadius: 4).frame(width: 60, height: 4).foregroundStyle(.green)
                            RoundedRectangle(cornerRadius: 4).frame(width: 40, height: 4).foregroundStyle(.green)
                            RoundedRectangle(cornerRadius: 4).frame(width: 80, height: 4).foregroundStyle(.green)
                        }
                        // .trailing = alignItems: 'flex-end'
                        VStack(alignment: .trailing) {
                            Text("trailing")
                                .font(.caption2).foregroundStyle(.secondary)
                            RoundedRectangle(cornerRadius: 4).frame(width: 60, height: 4).foregroundStyle(.orange)
                            RoundedRectangle(cornerRadius: 4).frame(width: 40, height: 4).foregroundStyle(.orange)
                            RoundedRectangle(cornerRadius: 4).frame(width: 80, height: 4).foregroundStyle(.orange)
                        }
                    }
                }

                // ============================================================
                // SECTION 2: HStack
                // ~ Analog: flexDirection: 'row'
                // ============================================================
                GroupBox("HStack — flexDirection: 'row'") {
                    // alignment = alignItems di RN (.top/.center/.bottom)
                    HStack(alignment: .center, spacing: 12) {
                        Text("Left")
                            .padding(8)
                            .background(Color.blue.opacity(0.2))
                            .cornerRadius(8)
                        Text("Center")
                            .padding(8)
                            .background(Color.green.opacity(0.2))
                            .cornerRadius(8)
                        Text("Right")
                            .padding(8)
                            .background(Color.orange.opacity(0.2))
                            .cornerRadius(8)
                    }

                    Divider()

                    // HStack alignment comparison
                    HStack(spacing: 16) {
                        VStack {
                            Text("top")
                                .font(.caption2).foregroundStyle(.secondary)
                            HStack(alignment: .top) {
                                Text("A").font(.caption)
                                Text("B\nB").font(.body)
                            }
                        }
                        VStack {
                            Text("center")
                                .font(.caption2).foregroundStyle(.secondary)
                            HStack(alignment: .center) {
                                Text("A").font(.caption)
                                Text("B\nB").font(.body)
                            }
                        }
                        VStack {
                            Text("bottom")
                                .font(.caption2).foregroundStyle(.secondary)
                            HStack(alignment: .bottom) {
                                Text("A").font(.caption)
                                Text("B\nB").font(.body)
                            }
                        }
                    }
                }

                // ============================================================
                // SECTION 3: ZStack
                // ~ Analog: position: 'absolute' + overlap
                //   (seperti dua View di-render di posisi yang sama)
                // ============================================================
                GroupBox("ZStack — overlap / position: 'absolute'") {
                    // ZStack menumpuk semua child — belakang ke depan (index kecil = paling belakang)
                    // alignment = posisi anchor overlap
                    ZStack(alignment: .bottomTrailing) {
                        // Layer BAWAH
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.blue.opacity(0.2))
                            .frame(height: 100)

                        // Layer TENGAH
                        Text("Background content")
                            .font(.headline)

                        // Layer ATAS — pojok kanan bawah karena alignment: .bottomTrailing
                        Circle()
                            .fill(Color.red)
                            .frame(width: 24, height: 24)
                            .overlay { Text("3").font(.caption).foregroundStyle(.white) }
                    }

                    Divider()

                    // ZStack alignment options
                    Text("alignment: topLeading / center / bottomTrailing")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                // ============================================================
                // SECTION 4: Nesting Stacks
                // ~ Analog: nested View dengan flexDirection berbeda di RN
                // ============================================================
                GroupBox("Nested Stacks — kombinasi") {
                    // Kartu produk: HStack (row) berisi VStack (column)
                    HStack(spacing: 12) {
                        // Gambar/icon di kiri
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.blue.opacity(0.3))
                            .frame(width: 60, height: 60)
                            .overlay {
                                Image(systemName: "iphone")
                                    .font(.title2)
                            }

                        // Teks di kanan — VStack
                        VStack(alignment: .leading, spacing: 4) {
                            Text("iPhone 15 Pro")
                                .font(.headline)
                            Text("From $999")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text("★★★★★")
                                .font(.caption)
                                .foregroundStyle(.orange)
                        }

                        Spacer()   // dorong konten ke kiri
                    }
                    .padding(12)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                }
            }
            .padding()
        }
        .navigationTitle("Stacks")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        StacksView()
    }
}
