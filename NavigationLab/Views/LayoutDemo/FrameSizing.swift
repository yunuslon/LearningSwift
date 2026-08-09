//
//  FrameSizing.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo frame, Spacer, padding — kontrol ukuran dan ruang di SwiftUI.
//
// Di React Native:
//   - width/height  → .frame(width:height:)
//   - flex: 1       → .frame(maxWidth: .infinity) / Spacer()
//   - padding       → .padding()
//   - margin        → TIDAK ADA di SwiftUI (pakai Spacer/padding parent)
// ============================================================================
struct FrameSizingView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // ============================================================
                // SECTION 1: frame fixed
                // ~ Analog: { width: 200, height: 50 } di RN StyleSheet
                // ============================================================
                GroupBox("frame — ukuran fixed") {
                    // .frame(width:height:) = ukuran pasti
                    // View TIDAK bisa lebih besar atau lebih kecil dari ini
                    Text("width: 200, height: 50")
                        .frame(width: 200, height: 50)
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(8)

                    // Hanya set salah satu dimensi
                    Text("width: 150 only")
                        .frame(width: 150)
                        .background(Color.green.opacity(0.2))
                        .cornerRadius(8)

                    Text("Di RN: style={{ width: 200, height: 50 }}")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                // ============================================================
                // SECTION 2: frame maxWidth / maxHeight
                // ~ Analog: flex: 1 atau width: '100%' di RN
                // ============================================================
                GroupBox("frame maxWidth — flex: 1 / width: '100%'") {
                    // maxWidth: .infinity = "ambil semua lebar yang tersedia"
                    // ~ Analog: flex: 1 atau width: '100%'
                    Text("maxWidth: .infinity")
                        .frame(maxWidth: .infinity)
                        .padding(8)
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(8)

                    // Kombinasi max + alignment
                    // alignment di sini = posisi KONTEN dalam frame
                    // bukan alignment parent container
                    Text("maxWidth + alignment: .leading")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(8)
                        .background(Color.green.opacity(0.2))
                        .cornerRadius(8)

                    Text("Di RN: style={{ flex: 1, alignSelf: 'stretch' }}")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                // ============================================================
                // SECTION 3: Spacer
                // ~ Analog: <View style={{ flex: 1 }} /> di dalam row/column
                // Spacer() = flexible space yang mengisi sisa ruang
                // ============================================================
                GroupBox("Spacer — flexible space") {
                    // Space-between dengan Spacer
                    // ~ Analog: justifyContent: 'space-between'
                    HStack {
                        Text("Left")
                        Spacer()          // fills all available space in between
                        Text("Right")
                    }
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)

                    // Multiple Spacers = space-evenly
                    HStack {
                        Spacer()
                        Text("A")
                        Spacer()
                        Text("B")
                        Spacer()
                        Text("C")
                        Spacer()
                    }
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)

                    // Spacer minLength = minimum space
                    HStack {
                        Text("Min 20pt space →")
                        Spacer(minLength: 20)
                        Text("← here")
                    }
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }

                // ============================================================
                // SECTION 4: padding
                // ~ Analog: padding di RN StyleSheet
                //
                // PENTING: SwiftUI TIDAK punya margin!
                //   Padding di SwiftUI = padding CSS (dalam border).
                //   Untuk "margin" = pakai padding di PARENT atau Spacer.
                // ============================================================
                GroupBox("padding — semua variasi") {
                    VStack(spacing: 8) {
                        // Semua sisi sama
                        Text(".padding(16) — semua sisi")
                            .padding(16)
                            .background(Color.blue.opacity(0.15))
                            .cornerRadius(8)

                        // Edge tertentu
                        Text(".padding(.horizontal, 16)")
                            .padding(.horizontal, 16)
                            .background(Color.green.opacity(0.15))
                            .cornerRadius(8)

                        Text(".padding(.vertical, 8)")
                            .padding(.vertical, 8)
                            .background(Color.orange.opacity(0.15))
                            .cornerRadius(8)

                        // Edge individual
                        Text(".padding(.leading, 32)")
                            .padding(.leading, 32)
                            .background(Color.purple.opacity(0.15))
                            .cornerRadius(8)

                        // Default padding (sistem tentukan — biasanya 16)
                        Text(".padding() — default system")
                            .padding()
                            .background(Color.red.opacity(0.15))
                            .cornerRadius(8)

                        Text("Di RN: paddingHorizontal, paddingVertical, paddingLeft, dll")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                // ============================================================
                // SECTION 5: fixedSize
                // Modifier khusus: paksa view pakai ukuran idealnya sendiri,
                // tidak stretch mengikuti parent.
                // ~ Analog: alignSelf: 'flex-start' di RN
                // ============================================================
                GroupBox("fixedSize — ukuran ideal konten") {
                    HStack {
                        // Tanpa fixedSize — Text tersebar mengisi HStack
                        Text("Tanpa fixedSize — teks ini bisa wrap/truncate")
                            .font(.caption)
                            .padding(8)
                            .background(Color.red.opacity(0.15))
                            .cornerRadius(8)

                        // Dengan fixedSize — Text minta ukuran sesuai konten
                        Text("fixedSize")
                            .font(.caption)
                            .fixedSize()   // pakai ukuran ideal teks ini
                            .padding(8)
                            .background(Color.green.opacity(0.15))
                            .cornerRadius(8)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Frame & Sizing")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        FrameSizingView()
    }
}
