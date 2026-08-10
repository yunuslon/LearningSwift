//
//  ReusableComponentView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo Generic Reusable View — component yang bekerja dengan TIPE APAPUN.
//
// ~ Analog TypeScript / React Native:
//   - Generic component: function List<T extends Item>({ items, renderItem }: Props<T>)
//   - FlatList: <FlatList<Post> data={posts} renderItem={({item}) => ...} />
//
// Di SwiftUI, generic view memungkinkan kita buat component yang:
//   1. Bekerja dengan tipe data apapun (Post, User, Task, dll)
//   2. Menerima custom render function via @ViewBuilder
//   3. Type-safe — compiler mendeteksi error kalau tipe tidak cocok
//
// Ini cara membuat component library / design system yang scalable.
// ============================================================================

// === GENERIC COMPONENT 1: GenericListCard<T> ===
// List card yang bisa menampilkan tipe data APAPUN yang Identifiable.
// ~ Analog: <Card<T> data={item} renderContent={(item) => ...} />
struct GenericListCard<T: Identifiable, Content: View>: View {
    // `items` = array data bertipe T (generic).
    // T: Identifiable = constraint → T harus punya `id`.
    // ~ Analog: data: T[] where T extends { id: string | number }
    let items: [T]

    // `rowContent` = render function untuk setiap item.
    // ~ Analog: renderItem={({item}) => <Row item={item} />}
    @ViewBuilder let rowContent: (T) -> Content

    var body: some View {
        VStack(spacing: 8) {
            ForEach(items) { item in
                rowContent(item)
                    .padding(12)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
            }
        }
    }
}

// === GENERIC COMPONENT 2: EmptyStateView<Content> ===
// View yang tampil saat data kosong — reusable di semua list.
// ~ Analog: <EmptyState icon="..." title="..." action={<Button />} />
struct EmptyStateView<Action: View>: View {
    let icon: String
    let title: String
    let message: String
    @ViewBuilder let action: Action

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text(title)
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            action
        }
        .padding(32)
        .frame(maxWidth: .infinity)
    }
}

// === GENERIC COMPONENT 3: LoadingContainer<Content> ===
// Container yang handle loading/error/loaded state — pattern dari Networking.
// Tapi sekarang REUSABLE untuk endpoint manapun.
// ~ Analog: <DataLoader<T> state={state} renderLoaded={(data) => ...} />
enum LoadingState<T> {
    case idle
    case loading
    case loaded(T)
    case error(String)
}

struct LoadingContainer<T, Content: View>: View {
    let state: LoadingState<T>
    let retryAction: () async -> Void
    @ViewBuilder let content: (T) -> Content

    var body: some View {
        Group {
            switch state {
            case .idle:
                Color.clear
            case .loading:
                VStack(spacing: 12) {
                    ProgressView()
                    Text("Memuat...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .loaded(let data):
                content(data)
            case .error(let message):
                EmptyStateView(
                    icon: "wifi.exclamationmark",
                    title: "Gagal memuat",
                    message: message
                ) {
                    Button("Coba Lagi") {
                        Task { await retryAction() }
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }
}

// ============================================================================
// VIEW DEMO
// ============================================================================

// Dummy models untuk demo generic
struct DemoProduct: Identifiable {
    let id = UUID()
    let name: String
    let price: Int
}

struct DemoContact: Identifiable {
    let id = UUID()
    let name: String
    let phone: String
}

struct ReusableComponentView: View {

    // Dummy data
    let products = [
        DemoProduct(name: "iPhone", price: 999),
        DemoProduct(name: "MacBook", price: 1999),
        DemoProduct(name: "AirPods", price: 249),
    ]

    let contacts = [
        DemoContact(name: "Yunus", phone: "+62 812-xxx"),
        DemoContact(name: "Ahmad", phone: "+62 815-xxx"),
    ]

    @State private var simulatedState: LoadingState<[DemoProduct]> = .idle

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // ============================================================
                // SECTION 1: GenericListCard — 1 component, 2 tipe data berbeda
                // ============================================================
                GroupBox("GenericListCard<Product>") {
                    // SAMA component, tapi data = Product
                    GenericListCard(items: products) { product in
                        HStack {
                            Image(systemName: "bag.fill")
                                .foregroundStyle(.blue)
                            Text(product.name)
                            Spacer()
                            Text("$\(product.price)")
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                GroupBox("GenericListCard<Contact> — SAMA component!") {
                    // SAMA component, tapi data = Contact
                    GenericListCard(items: contacts) { contact in
                        HStack {
                            Image(systemName: "person.circle.fill")
                                .foregroundStyle(.green)
                            VStack(alignment: .leading) {
                                Text(contact.name).bold()
                                Text(contact.phone)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                    }
                }

                // ============================================================
                // SECTION 2: EmptyStateView — reusable empty state
                // ============================================================
                GroupBox("EmptyStateView — reusable") {
                    EmptyStateView(
                        icon: "tray",
                        title: "Tidak ada data",
                        message: "Belum ada item yang ditambahkan. Tap tombol di bawah untuk mulai."
                    ) {
                        Button("Tambah Item") { }
                            .buttonStyle(.borderedProminent)
                    }
                }

                // ============================================================
                // SECTION 3: LoadingContainer — generic loading handler
                // ============================================================
                GroupBox("LoadingContainer<[Product]>") {
                    VStack(spacing: 12) {
                        HStack {
                            Button("Idle") { simulatedState = .idle }
                            Button("Loading") { simulatedState = .loading }
                            Button("Loaded") { simulatedState = .loaded(products) }
                            Button("Error") { simulatedState = .error("Network timeout") }
                        }
                        .font(.caption)
                        .buttonStyle(.bordered)

                        LoadingContainer(
                            state: simulatedState,
                            retryAction: { simulatedState = .loaded(products) }
                        ) { loadedProducts in
                            ForEach(loadedProducts) { p in
                                Text("✓ \(p.name)")
                            }
                        }
                        .frame(minHeight: 100)
                    }
                }

                // ============================================================
                // SECTION 4: Penjelasan
                // ============================================================
                GroupBox("Generic View Pattern") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Cara buat generic reusable view:")
                            .bold()
                        Text("1. struct MyView<T: Protocol, Content: View>: View")
                        Text("2. let items: [T] (data generic)")
                        Text("3. @ViewBuilder let content: (T) -> Content")
                        Text("4. ForEach(items) { item in content(item) }")

                        Divider()

                        Text("Keuntungan:")
                            .bold()
                        Text("• 1 component untuk banyak tipe data")
                        Text("• Type-safe — compiler cek tipe")
                        Text("• Composable — combine dengan modifier")
                        Text("• Design system ready")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("Generic Reusable")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        ReusableComponentView()
    }
}
