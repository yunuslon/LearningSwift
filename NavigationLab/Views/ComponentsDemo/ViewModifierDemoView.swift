//
//  ViewModifierDemoView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo ViewModifier — cara membuat "custom modifier" yang reusable.
//
// ~ Analog React Native / TypeScript:
//   - Custom hook: useCardStyle() → return style object
//   - HOC: withCard(Component) → return styled Component
//   - styled-components: styled(View)`padding: 16; border-radius: 8;`
//
// ViewModifier = struct yang conform protocol `ViewModifier`.
// Ia MEMBUNGKUS view yang ada dan menambahkan modifier/styling/behavior.
//
// Kenapa pakai ViewModifier bukan langsung inline modifier?
//   1. DRY — tidak copy-paste `.padding().background().cornerRadius()` berulang
//   2. Testable — bisa di-test secara terpisah
//   3. Composable — bisa digabung dengan modifier lain
//   4. Readable — `.modifier(CardStyle())` lebih jelas daripada 10 baris modifier
// ============================================================================

// === CUSTOM MODIFIER 1: CardStyle ===
// Membungkus view dengan padding + background + cornerRadius + shadow.
// ~ Analog: styled(View)`padding: 16; background: white; border-radius: 12; shadow: ...`
struct CardStyle: ViewModifier {
    // Parameter opsional — bisa dikonfigurasi saat dipakai
    var cornerRadius: CGFloat = 12
    var shadowRadius: CGFloat = 4

    // `body(content:)` = fungsi wajib.
    // `content` = view asli yang diberi modifier ini.
    // ~ Analog: `children` prop di React component / `WrappedComponent` di HOC.
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(Color(.systemBackground))
            .cornerRadius(cornerRadius)
            .shadow(color: .black.opacity(0.1), radius: shadowRadius, x: 0, y: 2)
    }
}

// === CUSTOM MODIFIER 2: SectionHeader ===
// Style khusus untuk header section — reusable di banyak screen.
struct SectionHeaderStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.headline)
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 4)
    }
}

// === CUSTOM MODIFIER 3: ConditionalModifier (Shimmer Loading) ===
// Modifier yang menambahkan loading shimmer effect.
// ~ Analog: custom hook useShimmer() yang return animated style
struct ShimmerModifier: ViewModifier {
    var isActive: Bool

    func body(content: Content) -> some View {
        if isActive {
            content
                .redacted(reason: .placeholder)
                .opacity(0.7)
        } else {
            content
        }
    }
}

// === CUSTOM MODIFIER 4: Badge (menambah overlay badge) ===
// ~ Analog: HOC withBadge(Component, count) di React
struct BadgeModifier: ViewModifier {
    let count: Int

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .topTrailing) {
                if count > 0 {
                    Text("\(count)")
                        .font(.caption2)
                        .bold()
                        .foregroundStyle(.white)
                        .padding(5)
                        .background(Color.red)
                        .clipShape(Circle())
                        .offset(x: 8, y: -8)
                }
            }
    }
}

// ============================================================================
// EXTENSION on View — cara membuat "shortcut" untuk .modifier()
// Ini BEST PRACTICE — agar pemanggilan lebih bersih.
//
// TANPA extension: Text("Hello").modifier(CardStyle())
// DENGAN extension: Text("Hello").cardStyle()
//
// ~ Analog: custom hook wrapper — useCardStyle() membungkus logic internal.
// ============================================================================
extension View {
    // Shortcut untuk CardStyle
    func cardStyle(cornerRadius: CGFloat = 12, shadow: CGFloat = 4) -> some View {
        modifier(CardStyle(cornerRadius: cornerRadius, shadowRadius: shadow))
    }

    // Shortcut untuk SectionHeaderStyle
    func sectionHeader() -> some View {
        modifier(SectionHeaderStyle())
    }

    // Shortcut untuk ShimmerModifier
    func shimmer(isActive: Bool) -> some View {
        modifier(ShimmerModifier(isActive: isActive))
    }

    // Shortcut untuk BadgeModifier
    func badge(count: Int) -> some View {
        modifier(BadgeModifier(count: count))
    }
}

// ============================================================================
// VIEW DEMO — menggunakan custom modifiers
// ============================================================================
struct ViewModifierDemoView: View {

    @State private var isLoading = true
    @State private var badgeCount = 3

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // ============================================================
                // SECTION 1: CardStyle modifier
                // ============================================================
                Text("Card Style").sectionHeader()

                VStack(alignment: .leading, spacing: 8) {
                    Text("Ini konten di dalam card")
                        .font(.headline)
                    Text("Styled dengan .cardStyle() — reusable di semua screen")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .cardStyle()    // ← 1 baris, bukan 4 baris modifier

                VStack(alignment: .leading, spacing: 8) {
                    Text("Card dengan custom radius")
                    Text("cornerRadius: 24, shadow: 8")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .cardStyle(cornerRadius: 24, shadow: 8)

                // ============================================================
                // SECTION 2: Shimmer modifier
                // ============================================================
                Text("Shimmer Loading").sectionHeader()

                Toggle("Loading", isOn: $isLoading)
                    .padding(.horizontal)

                VStack(alignment: .leading, spacing: 8) {
                    Text("John Doe").font(.headline)
                    Text("iOS Developer at Apple")
                    Text("San Francisco, CA")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .cardStyle()
                .shimmer(isActive: isLoading)   // ← composable dengan modifier lain

                // ============================================================
                // SECTION 3: Badge modifier
                // ============================================================
                Text("Badge Modifier").sectionHeader()

                HStack(spacing: 24) {
                    Image(systemName: "bell.fill")
                        .font(.title)
                        .badge(count: badgeCount)   // ← reusable badge

                    Image(systemName: "envelope.fill")
                        .font(.title)
                        .badge(count: 12)

                    Image(systemName: "cart.fill")
                        .font(.title)
                        .badge(count: 0)   // 0 = tidak tampil
                }

                Stepper("Badge count: \(badgeCount)", value: $badgeCount, in: 0...99)
                    .padding(.horizontal)

                // ============================================================
                // SECTION 4: Penjelasan pattern
                // ============================================================
                GroupBox("Pattern") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("1. Buat struct conform ViewModifier")
                        Text("2. Implement func body(content:) -> some View")
                        Text("3. Buat extension View { func myModifier() }")
                        Text("4. Pakai: .myModifier() di view manapun")

                        Divider()

                        Text("Kapan bikin ViewModifier?")
                            .bold()
                        Text("• Styling yang sama dipakai 3+ tempat")
                        Text("• Logika modifier yang kompleks (conditional)")
                        Text("• Butuh parameter yang bisa dikonfigurasi")
                        Text("• Ingin composable dengan modifier lain")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("ViewModifier")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        ViewModifierDemoView()
    }
}
