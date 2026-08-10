//
//  LoadingDemoView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI
internal import Combine

// ============================================================================
// Demo ProgressView & .redacted — loading indicators & skeleton screens.
//
// ~ Analog React Native:
//   - <ActivityIndicator />          → ProgressView() (circular spinner)
//   - Custom progress bar            → ProgressView(value:total:)
//   - Skeleton / Shimmer placeholder → .redacted(reason: .placeholder)
//
// Di SwiftUI ada 2 jenis ProgressView:
//   1. Indeterminate (spinner) — tidak tahu berapa lama (loading)
//   2. Determinate (progress bar) — tahu persentase (upload/download)
// ============================================================================
struct LoadingDemoView: View {

    // --- State untuk simulasi loading ---
    @State private var isLoading = false
    @State private var progress: Double = 0.0
    @State private var showSkeleton = true

    // Timer untuk simulasi progress
    let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // ============================================================
                // SECTION 1: ProgressView Indeterminate (Spinner)
                // ~ Analog: <ActivityIndicator size="small" /> di RN
                // ============================================================
                GroupBox("ProgressView — Spinner (indeterminate)") {
                    VStack(spacing: 16) {
                        // Default spinner — kecil, abu-abu.
                        // ~ Analog: <ActivityIndicator size="small" color="gray" />
                        ProgressView()

                        // Spinner dengan label
                        ProgressView("Memuat data...")

                        // Spinner dengan style custom
                        ProgressView()
                            .scaleEffect(2)    // perbesar 2x
                            .tint(.blue)       // warna custom

                        // Inline di HStack (seperti button loading)
                        HStack(spacing: 8) {
                            ProgressView()
                            Text("Processing...")
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }

                // ============================================================
                // SECTION 2: ProgressView Determinate (Progress Bar)
                // ~ Analog: custom <View style={{ width: `${percent}%` }} /> di RN
                //           atau library progress bar
                // ============================================================
                GroupBox("ProgressView — Progress Bar (determinate)") {
                    VStack(spacing: 12) {
                        // ProgressView(value:total:) = progress bar.
                        // value = progress saat ini, total = max (default 1.0).
                        // ~ Analog: <ProgressBar progress={0.6} /> di RN
                        ProgressView(value: progress, total: 100)
                            .tint(.green)

                        Text("Progress: \(Int(progress))%")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        // Dengan label + currentValueLabel
                        ProgressView(value: progress, total: 100) {
                            Text("Upload")
                                .font(.caption)
                        } currentValueLabel: {
                            Text("\(Int(progress))/100 MB")
                                .font(.caption2)
                        }

                        HStack {
                            Button("Reset") { progress = 0 }
                                .buttonStyle(.bordered)
                            Button("Complete") { progress = 100 }
                                .buttonStyle(.bordered)
                        }
                    }
                    .padding(.vertical, 4)
                }
                // Timer: simulasi progress naik otomatis
                .onReceive(timer) { _ in
                    if progress < 100 {
                        progress += 0.5
                    }
                }

                // ============================================================
                // SECTION 3: .redacted — Skeleton/Placeholder loading
                // ~ Analog: Skeleton/Shimmer placeholder di RN
                //           (react-native-skeleton-placeholder)
                //
                // .redacted(reason: .placeholder) = konten ditampilkan tapi
                // "diblur/abu-abu" sebagai placeholder saat data belum siap.
                // SwiftUI OTOMATIS mengganti semua Text/Image menjadi abu-abu.
                // ============================================================
                GroupBox(".redacted — Skeleton Placeholder") {
                    VStack(spacing: 12) {
                        Toggle("Show Skeleton", isOn: $showSkeleton)

                        // Contoh card — kalau showSkeleton = true,
                        // semua konten jadi placeholder abu-abu.
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 12) {
                                Circle()
                                    .fill(Color.blue.opacity(0.3))
                                    .frame(width: 50, height: 50)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("John Doe")
                                        .font(.headline)
                                    Text("iOS Developer")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            Text("Lorem ipsum dolor sit amet, consectetur adipiscing elit.")
                                .font(.body)
                                .lineLimit(2)
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        // .redacted = bikin semua child jadi placeholder.
                        // Konten tetap ada (layout preserved), tapi di-mask abu-abu.
                        // ~ Analog: <SkeletonPlaceholder> wrapper di RN
                        .redacted(reason: showSkeleton ? .placeholder : [])
                    }
                }

                // ============================================================
                // SECTION 4: Overlay Loading (full screen spinner)
                // ~ Analog: modal transparent + ActivityIndicator besar
                //           atau library loading overlay di RN
                // ============================================================
                GroupBox("Overlay Loading (full screen)") {
                    Button(isLoading ? "Loading..." : "Simulasi Loading 2 detik") {
                        simulateLoading()
                    }
                    .disabled(isLoading)

                    Text("Tap tombol → overlay loading muncul di atas konten")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                // ============================================================
                // SECTION 5: Catatan
                // ============================================================
                GroupBox("Catatan") {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("• ProgressView() = spinner (indeterminate)")
                        Text("• ProgressView(value:total:) = bar (determinate)")
                        Text("• .redacted(reason: .placeholder) = skeleton")
                        Text("• .overlay + ZStack = full screen loading")
                        Text("• .tint(.color) = ubah warna spinner/bar")
                        Text("• .scaleEffect(2) = perbesar spinner")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("Loading States")
        .navigationBarTitleDisplayMode(.inline)
        // Overlay loading — muncul di atas SEMUA konten saat isLoading = true.
        // ~ Analog: <Modal transparent visible={isLoading}><ActivityIndicator /></Modal>
        .overlay {
            if isLoading {
                // ZStack = layer di atas konten.
                ZStack {
                    // Background semi-transparan
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    // Spinner + text
                    VStack(spacing: 12) {
                        ProgressView()
                            .scaleEffect(1.5)
                            .tint(.white)
                        Text("Mohon tunggu...")
                            .foregroundStyle(.white)
                            .font(.subheadline)
                    }
                    .padding(24)
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
                }
            }
        }
    }

    // Simulasi loading 2 detik.
    private func simulateLoading() {
        isLoading = true
        // Task.sleep = delay async (analog setTimeout).
        Task {
            try? await Task.sleep(for: .seconds(2))
            isLoading = false
        }
    }
}

#Preview {
    NavigationStack {
        LoadingDemoView()
    }
}
