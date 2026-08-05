//
//  ItemDetailView.swift
//  NavigationLab
//
//  Created by M Yunus on 04/08/26.
//

import SwiftUI

// ItemDetailView = screen detail yang menerima objek Item utuh.
// ~ Analog dengan navigation.navigate('Detail', { item }) → route.params.item.
struct ItemDetailView: View {

    // Menerima objek Item lengkap sebagai property (bukan cuma id).
    // Ini pola value-based navigation: data di-passing langsung dari NavigationLink.
    let item: Item

    var body: some View {

        // VStack dengan spacing 16 = jarak antar child.
        // ~ Analog dengan gap: 16 pada flexbox column.
        VStack(spacing: 16) {
            Text(item.title)
                .font(.largeTitle)      // Modifier = styling, ~ gaya React StyleSheet
            Text(item.subtitle)
                .font(.body)
                .foregroundColor(.gray)
            Text("ID: \(item.id)")
        }
        .navigationTitle(item.title)
    }
}
