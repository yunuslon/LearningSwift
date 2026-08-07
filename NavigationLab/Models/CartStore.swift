//
//  CartStore.swift
//  NavigationLab
//
//  Created by M Yunus on 06/08/26.
//

import Foundation

// CartStore = contoh store dengan array (lebih kompleks dari CounterStore).
// Akan dipakai untuk demo @Environment (React Context analog).
//
// @Observable memungkinkan SwiftUI melacak PROPERTI MANA yang dibaca oleh
// setiap view — sehingga hanya view yang membaca properti tertentu yang
// di-re-render saat properti itu berubah. Ini lebih efisien dari
// ObservableObject yang selalu broadcast semua perubahan.
// ~ Analog: Zustand dengan selector — hanya re-render kalau slice berubah.
//
// Penggunaan:
//   - Lokal:  @State private var cart = CartStore()
//   - Global: inject .environment(cart) → baca @Environment(CartStore.self)
@Observable
class CartStore {

    // Array item di cart.
    // ~ Analog: state.items = [] di Redux/Zustand.
    var items: [String] = []

    // Computed property = derived state (dihitung otomatis dari `items`).
    // SwiftUI juga melacak computed property — kalau `items` berubah,
    // view yang membaca `count` ikut re-render.
    // ~ Analog: selector di Zustand: (s) => s.items.length
    //           atau useMemo(() => items.length, [items]) di RN.
    var count: Int {
        items.count
    }

    // ~ Analog: dispatch({ type: 'ADD_ITEM', payload: item })
    func add(item: String) {
        items.append(item)
    }

    // firstIndex(of:) = cari index pertama yang cocok.
    // Memerlukan elemen conform Equatable (String sudah Equatable).
    // ~ Analog: const idx = items.findIndex(i => i === item); items.splice(idx, 1)
    func remove(item: String) {
        if let index = items.firstIndex(of: item) {
            items.remove(at: index)
        }
    }

    // removeAll() = hapus semua elemen dari array.
    // ~ Analog: setItems([])
    func clear() {
        items.removeAll()
    }
}
