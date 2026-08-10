//
//  ExtensionDemoView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo View Extension — utility functions yang dipasang langsung ke View/tipe.
//
// ~ Analog TypeScript / React Native:
//   - Utility functions: formatDate(date), capitalize(str)
//   - Helper hooks: useDebounce(value, delay)
//   - Extension methods: Array.prototype.last (JS)
//
// Extension di Swift = menambah method/property ke tipe yang SUDAH ADA
// tanpa perlu subclass atau modifikasi source code asli.
//
// Ini salah satu fitur paling powerful Swift yang TIDAK ada di TypeScript:
//   - TS: tidak bisa tambah method ke String/Array tanpa prototype hack
//   - Swift: `extension String { func customMethod() {} }` — aman & type-safe
// ============================================================================

// === EXTENSION 1: View helpers ===
// Modifier shortcut yang sering dipakai berulang kali.
extension View {
    // Buat frame full width — sering dipakai untuk button/card.
    // ~ Analog: style={{ width: '100%' }}
    func fullWidth(alignment: Alignment = .center) -> some View {
        frame(maxWidth: .infinity, alignment: alignment)
    }

    // Conditional modifier — apply modifier HANYA kalau kondisi true.
    // ~ Analog: style={condition ? styles.active : undefined}
    // SANGAT berguna untuk avoid code duplication.
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }

    // Hide view (tetap di layout, tapi invisible)
    // ~ Analog: style={{ opacity: 0 }} (beda dari display: 'none')
    func hidden(_ isHidden: Bool) -> some View {
        opacity(isHidden ? 0 : 1)
    }
}

// === EXTENSION 2: String helpers ===
// ~ Analog: utility functions di utils/string.ts
extension String {
    // Capitalize first letter only (bukan .capitalized yang semua kata).
    // ~ Analog: str.charAt(0).toUpperCase() + str.slice(1)
    var capitalizedFirst: String {
        guard let first = self.first else { return self }
        return first.uppercased() + dropFirst()
    }

    // Truncate dengan ellipsis
    // ~ Analog: str.length > max ? str.slice(0, max) + '...' : str
    func truncated(to maxLength: Int) -> String {
        if count <= maxLength { return self }
        return String(prefix(maxLength)) + "..."
    }

    // Check if valid email (sederhana)
    var isValidEmail: Bool {
        contains("@") && contains(".")
    }
}

// === EXTENSION 3: Date helpers ===
// ~ Analog: dayjs(date).format('DD MMM YYYY') atau date-fns format()
extension Date {
    // Format tanggal relatif (baru saja, 5 menit lalu, dst)
    var relativeFormatted: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }

    // Format tanggal pendek: "10 Aug 2026"
    var shortFormatted: String {
        formatted(date: .abbreviated, time: .omitted)
    }
}

// === EXTENSION 4: Array helpers ===
// ~ Analog: lodash utility atau Array prototype extensions
extension Array {
    // Safe subscript — return nil bukan crash kalau out of bounds.
    // ~ Analog: arr[index] ?? undefined (tapi di Swift, arr[index] crash!)
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

// === EXTENSION 5: Color helpers ===
// ~ Analog: color library / theme utilities
extension Color {
    // Warna dari hex string
    // ~ Analog: <View style={{ backgroundColor: '#FF6B35' }} />
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6: // RGB
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// ============================================================================
// VIEW DEMO — menggunakan semua extension di atas
// ============================================================================
struct ExtensionDemoView: View {

    @State private var email = ""
    @State private var showBorder = true

    let sampleDate = Date().addingTimeInterval(-3600 * 2) // 2 jam lalu
    let longText = "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod"

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // ============================================================
                // SECTION 1: View extensions
                // ============================================================
                GroupBox("View Extensions") {
                    VStack(spacing: 12) {
                        // .fullWidth()
                        Text("fullWidth()")
                            .padding(8)
                            .fullWidth()
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(8)

                        // .if() conditional modifier
                        Text(".if(condition) { $0.border(...) }")
                            .padding(8)
                            .if(showBorder) { view in
                                view
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color.blue, lineWidth: 2)
                                    )
                            }

                        Toggle("Show border", isOn: $showBorder)
                    }
                }

                // ============================================================
                // SECTION 2: String extensions
                // ============================================================
                GroupBox("String Extensions") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("capitalizedFirst:")
                        Text("\"hello world\".capitalizedFirst = \("hello world".capitalizedFirst)")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(.blue)

                        Divider()

                        Text("truncated(to: 20):")
                        Text("\"\(longText)\".truncated(to: 20) = \"\(longText.truncated(to: 20))\"")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(.blue)

                        Divider()

                        Text("isValidEmail:")
                        TextField("Email", text: $email)
                            .textFieldStyle(.roundedBorder)
                        Text("\"\(email)\".isValidEmail = \(email.isValidEmail ? "true" : "false")")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(email.isValidEmail ? .green : .red)
                    }
                }

                // ============================================================
                // SECTION 3: Date extensions
                // ============================================================
                GroupBox("Date Extensions") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("relativeFormatted:")
                        Text("2 jam lalu → \"\(sampleDate.relativeFormatted)\"")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(.blue)

                        Divider()

                        Text("shortFormatted:")
                        Text("Date() → \"\(Date().shortFormatted)\"")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(.blue)
                    }
                }

                // ============================================================
                // SECTION 4: Array safe subscript
                // ============================================================
                GroupBox("Array Extension") {
                    VStack(alignment: .leading, spacing: 8) {
                        let arr = ["A", "B", "C"]
                        Text("let arr = [\"A\", \"B\", \"C\"]")
                        Text("arr[safe: 1] = \(arr[safe: 1] ?? "nil")")
                            .foregroundStyle(.blue)
                        Text("arr[safe: 10] = \(arr[safe: 10] ?? "nil") (tidak crash!)")
                            .foregroundStyle(.orange)
                        Text("arr[10] → CRASH ❌ (tanpa safe subscript)")
                            .foregroundStyle(.red)
                    }
                    .font(.system(.caption, design: .monospaced))
                }

                // ============================================================
                // SECTION 5: Color hex
                // ============================================================
                GroupBox("Color(hex:) Extension") {
                    HStack(spacing: 12) {
                        Circle().fill(Color(hex: "FF6B35")).frame(width: 30, height: 30)
                        Text("#FF6B35")
                        Circle().fill(Color(hex: "2EC4B6")).frame(width: 30, height: 30)
                        Text("#2EC4B6")
                        Circle().fill(Color(hex: "7B2CBF")).frame(width: 30, height: 30)
                        Text("#7B2CBF")
                    }
                    .font(.caption)
                }

                // ============================================================
                // SECTION 6: Penjelasan
                // ============================================================
                GroupBox("Extension Pattern") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("extension TipeYangAda {")
                        Text("    func newMethod() -> ReturnType { ... }")
                        Text("    var newProperty: Type { ... }")
                        Text("}")

                        Divider()

                        Text("Keuntungan:")
                            .bold()
                        Text("• Tambah method ke tipe bawaan (String, Date, View)")
                        Text("• Tidak perlu subclass atau modify source")
                        Text("• Auto-complete langsung muncul di Xcode")
                        Text("• Bisa conform protocol via extension")
                        Text("• TIDAK ADA di TypeScript (butuh prototype hack)")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("View Extension")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        ExtensionDemoView()
    }
}
