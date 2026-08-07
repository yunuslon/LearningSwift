//
//  EnvironmentDemoView.swift
//  NavigationLab
//
//  Created by M Yunus on 06/08/26.
//

import SwiftUI

// Demo @Environment — inject store global ke seluruh view tree.
// ~ Analog: React Context (createContext + useContext + Provider).
//
// Alur:
//   1. Parent inject: .environment(cartStore)
//   2. Child baca:    @Environment(CartStore.self) var cart

// --- CHILD: CartBadgeView ---
// View kecil yang HANYA membaca count dari cart.
// ~ Analog: component yang hanya consume context, tidak perlu props drilling.
struct CartBadgeView: View {

    // @Environment membaca store yang sudah diinjeksi di parent tree.
    // ~ Analog: const cart = useContext(CartContext)
    @Environment(CartStore.self) var cart

    var body: some View {
        Label("Cart: \(cart.count) item", systemImage: "cart.fill")
            .font(.headline)
            .padding(8)
            .background(
                cart.count > 0
                    ? Color.green.opacity(0.2) : Color.gray.opacity(0.1)
            )
            .cornerRadius(8)
    }
}

// --- CHILD: CartItemListView ---
// View yang membaca items dan bisa remove.
struct CartItemListView: View {
    @Environment(CartStore.self) var cart

    var body: some View {
        if cart.items.isEmpty {
            Text("Cart kosong")
                .foregroundStyle(.secondary)
        } else {
            ForEach(cart.items, id: \.self) { item in
                HStack {
                    Text(item)
                    Spacer()
                    Button("Hapus") {
                        cart.remove(item: item)
                    }
                    .foregroundStyle(.red)
                    .font(.caption)
                }
            }
        }
    }
}

struct EnvironmentDemoView: View {
    
    // Store DIMILIKI di sini, lalu diinject ke semua child via .environment().
    // ~ Analog: const cartStore = useCartStore()
    //          <CartContext.Provider value={cartStore}>
    @State private var cart = CartStore()

    let products = ["iPhone", "iPad", "MacBook", "AirPods", "Apple Watch"]
    
    var body: some View {
        Form {

            Section("Cart Status (dari child via @Environment)") {
                // CartBadgeView tidak menerima props — ia baca sendiri dari environment.
                // ~ Analog: <CartBadge /> yang pakai useContext di dalamnya.
                CartBadgeView()
            }

            Section("Produk — Tambah ke Cart") {
                ForEach(products, id: \.self) { product in
                    HStack {
                        Text(product)
                        Spacer()
                        Button("+ Tambah") {
                            cart.add(item: product)
                        }
                        .buttonStyle(.bordered)
                        .tint(.blue)
                        .font(.caption)
                    }
                }
            }

            Section("Isi Cart") {
                // CartItemListView juga baca dari environment — tanpa props.
                CartItemListView()
            }

            Section {
                Button("Clear Cart", role: .destructive) {
                    cart.clear()
                }
            }
        }
        // INJECT store ke semua descendant view tree.
        // ~ Analog: <CartContext.Provider value={cart}>
        .environment(cart)
        .navigationTitle("@Environment (Context)")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        EnvironmentDemoView()
            .environment(CartStore())
    }
}
