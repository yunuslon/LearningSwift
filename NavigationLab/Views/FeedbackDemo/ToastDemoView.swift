//
//  ToastDemoView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo Toast / Snackbar — feedback sementara yang hilang otomatis.
//
// ~ Analog React Native:
//   - ToastAndroid.show("message", ToastAndroid.SHORT)
//   - react-native-toast-message
//   - Snackbar dari react-native-paper
//
// PENTING: SwiftUI TIDAK punya Toast bawaan.
// Kita buat sendiri dengan:
//   - @State + .overlay + withAnimation + Task.sleep (auto dismiss)
//
// Alternatif di production: pakai library pihak ketiga, atau buat
// ViewModifier reusable (lihat modul Custom Components nanti).
// ============================================================================
struct ToastDemoView: View {

    // --- State ---
    // Toast message yang sedang ditampilkan (nil = tersembunyi).
    // ~ Analog: const [toast, setToast] = useState<string | null>(null)
    @State private var toastMessage: String? = nil
    @State private var toastType: ToastType = .info

    // Enum untuk tipe toast (warna berbeda).
    enum ToastType {
        case success, error, info, warning

        var color: Color {
            switch self {
            case .success: return .green
            case .error:   return .red
            case .info:    return .blue
            case .warning: return .orange
            }
        }

        var icon: String {
            switch self {
            case .success: return "checkmark.circle.fill"
            case .error:   return "xmark.circle.fill"
            case .info:    return "info.circle.fill"
            case .warning: return "exclamationmark.triangle.fill"
            }
        }
    }

    var body: some View {
        Form {
            // ============================================================
            // SECTION 1: Trigger toast — berbagai tipe
            // ============================================================
            Section("Tap untuk tampilkan toast") {
                Button("Success Toast") {
                    showToast("Berhasil disimpan!", type: .success)
                }
                .foregroundStyle(.green)

                Button("Error Toast") {
                    showToast("Gagal menghubungi server", type: .error)
                }
                .foregroundStyle(.red)

                Button("Info Toast") {
                    showToast("Data telah diperbarui", type: .info)
                }

                Button("Warning Toast") {
                    showToast("Koneksi lambat", type: .warning)
                }
                .foregroundStyle(.orange)
            }

            // ============================================================
            // SECTION 2: Penjelasan implementasi
            // ============================================================
            Section("Cara implementasi") {
                Text("1. @State var toastMessage: String? = nil")
                Text("2. .overlay { if let msg = toastMessage { ToastView } }")
                Text("3. showToast() → set message + Task.sleep → set nil")
                Text("4. withAnimation untuk animasi masuk/keluar")
                Text("5. .transition(.move + .opacity) untuk efek")
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            Section("Catatan") {
                Text("• SwiftUI TIDAK punya Toast bawaan")
                Text("• Ini implementasi custom sederhana")
                Text("• Di production: pakai ViewModifier reusable")
                Text("• Atau library: AlertToast, PopupView, dll")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .navigationTitle("Toast / Snackbar")
        .navigationBarTitleDisplayMode(.inline)
        // OVERLAY: toast muncul di atas konten, posisi atas layar.
        .overlay(alignment: .top) {
            // Hanya tampil kalau toastMessage != nil.
            if let message = toastMessage {
                // Toast view — HStack dengan icon + teks.
                HStack(spacing: 10) {
                    Image(systemName: toastType.icon)
                        .foregroundStyle(.white)
                    Text(message)
                        .foregroundStyle(.white)
                        .font(.subheadline)
                        .bold()
                    Spacer()
                    // Tombol dismiss manual (opsional)
                    Button {
                        dismissToast()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundStyle(.white.opacity(0.7))
                            .font(.caption)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(toastType.color)
                .cornerRadius(12)
                .shadow(radius: 4)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                // Animasi masuk/keluar
                // .transition = animasi saat view INSERT/REMOVE dari hierarki.
                // .move(edge: .top) = slide dari atas.
                // .combined(with: .opacity) = fade + slide bersamaan.
                // ~ Analog: Animated.timing + translateY + opacity di RN
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        // animasi otomatis saat toastMessage berubah (nil ↔ value).
        .animation(.spring(duration: 0.3), value: toastMessage)
    }

    // =========================================================================
    // showToast() — tampilkan toast lalu auto-dismiss setelah 2.5 detik.
    //
    // ~ Analog:
    //   Toast.show({ type: 'success', text1: message })
    //   setTimeout(() => Toast.hide(), 2500)
    // =========================================================================
    private func showToast(_ message: String, type: ToastType) {
        toastType = type
        // withAnimation = bungkus state change agar SwiftUI animasikan perubahan.
        // ~ Analog: LayoutAnimation.configureNext() di RN
        withAnimation {
            toastMessage = message
        }
        // Auto-dismiss setelah 2.5 detik.
        // Task = async context (analog setTimeout).
        Task {
            try? await Task.sleep(for: .seconds(2.5))
            dismissToast()
        }
    }

    private func dismissToast() {
        withAnimation {
            toastMessage = nil
        }
    }
}

#Preview {
    NavigationStack {
        ToastDemoView()
    }
}
