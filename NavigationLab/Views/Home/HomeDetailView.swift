//
//  HomeDetailView.swift
//  NavigationLab
//
//  Created by M Yunus on 04/08/26.
//

import SwiftUI

// HomeDetailView = screen DETAIL di dalam tab Home.
// Menerima `itemId` lewat property — beginilah SwiftUI meneruskan data antar screen.
// ~ Analog dengan route.params.itemId di React Navigation.
struct HomeDetailView: View {

    // `let` property yang diisi saat view dibuat (immutable).
    // ~ Analog dengan prop yang di-passing saat render <HomeDetail itemId={id} />.
    let itemId: Int

    var body: some View {

        // VStack = vertical stack → child disusun atas ke bawah.
        // ~ Analog dengan flexDirection: 'column'.
        VStack {
            Text("Detail for Item \(itemId)")
            Text("This is inside Home tab's stack")
                .foregroundColor(.gray)
        }
        .navigationTitle("Item \(itemId)")
    }
}
