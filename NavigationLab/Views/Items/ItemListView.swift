//
//  ItemListView.swift
//  NavigationLab
//
//  Created by M Yunus on 04/08/26.
//

import SwiftUI

// ItemListView = screen list + navigation (contoh value-based navigation).
// ~ Analog dengan screen ber-FlatList yang menavigasi ke Detail di React Navigation.
struct ItemListView: View {

    // Hardcoded data (nanti diganti dengan hasil fetch API).
    // ~ Analog dengan data hasil useState + useEffect di RN.
    let items: [Item] = [
        Item(id: 1, title: "SwiftUI", subtitle: "Declarative UI framework"),
        Item(id: 2, title: "UIKit", subtitle: "Imperative UI framework"),
        Item(id: 3, title: "Combine", subtitle: "Reactive programming"),
    ]

    var body: some View {

        // NavigationStack = Stack.Navigator di React Navigation.
        // Container untuk push/pop screen, back button muncul otomatis.
        NavigationStack {

            // List = FlatList/SectionList di RN — virtualized & lazy rendering.
            // Karena Item: Identifiable, cukup List(items) — tidak perlu id param.
            List(items) { item in

                // NavigationLink(value:) = value-based navigation (pattern MODERN).
                // Nilai `item` di-push ke navigation path, lalu SwiftUI mencocokkannya
                // dengan navigationDestination yang sudah di-register.
                // ~ Analog dengan navigation.navigate('Detail', { item }).
                NavigationLink(value: item) {
                    Text(item.title)
                }
            }
            .navigationTitle("Frameworks")

            // navigationDestination = REGISTER screen (seperti Stack.Screen).
            // Artinya: "kalau ada nilai ber-tipe Item di path, tampilkan ItemDetailView".
            // Klosure menerima nilai (item) dan me-return destination view.
            // PENTING: modifier ini TIDAK boleh ditaruh di dalam List — harus di
            // level NavigationStack, supaya stack selalu bisa melihatnya.
            .navigationDestination(for: Item.self) { item in
                ItemDetailView(item: item)
            }
        }
    }
}

#Preview {
    ItemListView()
}
