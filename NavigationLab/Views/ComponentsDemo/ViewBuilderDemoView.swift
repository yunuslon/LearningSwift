//
//  ViewBuilderDemoView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo @ViewBuilder — cara menerima "children" atau "render props" di SwiftUI.
//
// ~ Analog React Native / TypeScript:
//   - children prop:  <Card>{content}</Card>
//   - render props:   <List renderItem={(item) => <Row item={item} />} />
//   - slot pattern:   <Layout header={<Header />} body={<Body />} />
//
// @ViewBuilder = atribut yang memungkinkan closure/property mengembalikan
// MULTIPLE views (seperti JSX children yang bisa berisi banyak elemen).
//
// Tanpa @ViewBuilder, closure hanya bisa return 1 view.
// Dengan @ViewBuilder, bisa return if/else, switch, dan multiple views.
// ============================================================================

// === COMPONENT 1: CustomCard — menerima content sebagai children ===
// ~ Analog:
//   function CustomCard({ title, children }: { title: string; children: ReactNode }) {
//     return <View style={styles.card}><Text>{title}</Text>{children}</View>
//   }
struct CustomCard<Content: View>: View {
    // `title` = prop biasa (String)
    let title: String
    // `content` = children prop (view apapun)
    // @ViewBuilder memungkinkan caller menulis multiple views di closure.
    // Generic `Content: View` = tipe apapun yang conform View.
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header
            Text(title)
                .font(.headline)
                .foregroundStyle(.primary)

            // Children/content dari caller
            content
        }
        .padding(16)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// === COMPONENT 2: ConditionalContainer — render berdasarkan kondisi ===
// ~ Analog:
//   function ConditionalWrapper({ condition, wrapper, children }) {
//     return condition ? wrapper(children) : children
//   }
struct ConditionalContainer<Content: View>: View {
    let condition: Bool
    @ViewBuilder let content: Content

    var body: some View {
        if condition {
            content
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
        } else {
            content
        }
    }
}

// === COMPONENT 3: SectionCard — slot pattern (header + body) ===
// ~ Analog:
//   function SectionCard({ header, body }: { header: ReactNode; body: ReactNode }) {
//     return <View><View>{header}</View><View>{body}</View></View>
//   }
//
// PENTING: Generic type dan property TIDAK boleh bernama `body` atau `Body`
// karena View protocol sudah punya `var body: some View`.
// Nama "Body" juga sudah ada di SwiftUI internal. Gunakan nama lain.
struct SectionCard<Header: View, BodyContent: View>: View {
    @ViewBuilder let header: Header
    @ViewBuilder let bodyContent: BodyContent

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header slot
            header
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.blue.opacity(0.1))

            // Body content slot
            bodyContent
                .padding(12)
        }
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 2)
    }
}

// === COMPONENT 4: AsyncButton — button dengan loading state ===
// ~ Analog: custom <LoadingButton onPress={async fn} loading={state} />
struct AsyncButton<Label: View>: View {
    // Aksi async yang dijalankan saat tap
    let action: () async -> Void
    // Label (children) dari button
    @ViewBuilder let label: Label

    @State private var isLoading = false

    var body: some View {
        Button {
            guard !isLoading else { return }
            isLoading = true
            Task {
                await action()
                isLoading = false
            }
        } label: {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .scaleEffect(0.8)
                }
                label
                    .opacity(isLoading ? 0.6 : 1)
            }
        }
        .disabled(isLoading)
    }
}

// ============================================================================
// VIEW DEMO
// ============================================================================
struct ViewBuilderDemoView: View {

    @State private var showBorder = true
    @State private var savedMessage = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // ============================================================
                // SECTION 1: CustomCard — children pattern
                // ~ Analog: <CustomCard title="...">content here</CustomCard>
                // ============================================================
                GroupBox("CustomCard — children pattern") {
                    // Trailing closure = children content
                    CustomCard(title: "User Profile") {
                        // Semua ini = "children" yang masuk ke @ViewBuilder content
                        Text("Yunus")
                            .font(.body)
                        Text("iOS Developer")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        HStack {
                            Image(systemName: "star.fill").foregroundStyle(.orange)
                            Text("4.8").font(.caption)
                        }
                    }

                    CustomCard(title: "Stats") {
                        HStack(spacing: 24) {
                            VStack { Text("120").bold(); Text("Posts").font(.caption) }
                            VStack { Text("3.4k").bold(); Text("Followers").font(.caption) }
                            VStack { Text("89").bold(); Text("Following").font(.caption) }
                        }
                    }
                }

                // ============================================================
                // SECTION 2: ConditionalContainer
                // ============================================================
                GroupBox("ConditionalContainer") {
                    Toggle("Show border", isOn: $showBorder)

                    ConditionalContainer(condition: showBorder) {
                        Text("Konten ini dibungkus kalau condition = true")
                    }

                    Text("condition: true → padding + background")
                        .font(.caption).foregroundStyle(.secondary)
                    Text("condition: false → tanpa wrapper")
                        .font(.caption).foregroundStyle(.secondary)
                }

                // ============================================================
                // SECTION 3: SectionCard — slot pattern
                // ~ Analog: <SectionCard header={...} body={...} />
                // ============================================================
                GroupBox("SectionCard — slot pattern") {
                    SectionCard {
                        // header slot
                        Label("Notifications", systemImage: "bell.fill")
                            .font(.headline)
                    } bodyContent: {
                        // body content slot
                        VStack(alignment: .leading, spacing: 8) {
                            Text("You have 5 new notifications")
                            Text("Last updated: 2 min ago")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                // ============================================================
                // SECTION 4: AsyncButton — button dengan loading
                // ============================================================
                GroupBox("AsyncButton — loading state otomatis") {
                    AsyncButton {
                        // Simulasi async action (2 detik)
                        try? await Task.sleep(for: .seconds(2))
                        savedMessage = "Saved at \(Date().formatted(date: .omitted, time: .shortened))"
                    } label: {
                        Label("Save", systemImage: "square.and.arrow.down")
                    }
                    .buttonStyle(.borderedProminent)

                    if !savedMessage.isEmpty {
                        Text(savedMessage)
                            .font(.caption)
                            .foregroundStyle(.green)
                    }

                    Text("Tap → loading spinner otomatis → selesai")
                        .font(.caption).foregroundStyle(.secondary)
                }

                // ============================================================
                // SECTION 5: Penjelasan
                // ============================================================
                GroupBox("@ViewBuilder Pattern") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Cara buat custom component yang terima children:")
                            .bold()
                        Text("1. Tambah Generic: struct MyView<Content: View>")
                        Text("2. Tambah property: @ViewBuilder let content: Content")
                        Text("3. Pakai `content` di body")
                        Text("4. Caller: MyView { Text(\"child 1\"); Text(\"child 2\") }")

                        Divider()

                        Text("Slot pattern (multiple children):")
                            .bold()
                        Text("struct MyView<H: View, B: View> {")
                        Text("  @ViewBuilder let header: H")
                        Text("  @ViewBuilder let bodyContent: B")
                        Text("}")
                        Text("⚠️ Jangan pakai nama 'body'/'Body' — bentrok View protocol")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("@ViewBuilder")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        ViewBuilderDemoView()
    }
}
