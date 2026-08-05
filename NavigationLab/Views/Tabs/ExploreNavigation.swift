//
//  ExploreNavigation.swift
//  NavigationLab
//
//  Created by M Yunus on 05/08/26.
//

import SwiftUI

// ExploreNavigation = root screen tab Explore: List + toolbar + sheet.
struct ExploreNavigation: View {

    // State untuk menampilkan/menyembunyikan sheet filter.
    @State private var showFilter = false

    var body: some View {
        NavigationStack {
            List {

                // STRING-based navigation: NavigationLink(destination:) klasik.
                // Simpel untuk screen statis, tapi destination tidak bisa
                // dipicu secara programmatic (tidak ada nilai di path).
                // ~ Analog dengan <Stack.Screen> + navigation.navigate('Topic').
                ForEach(["SwiftUI", "UIKit", "Combine"], id: \.self) { topic in
                    NavigationLink(topic) {
                        Text("Learn about \(topic)")
                            .navigationTitle(topic)
                    }
                }
            }
            .navigationTitle("Explore")

            // .toolbar = tombol di navigation bar (posisi default: kanan atas).
            // ~ Analog dengan headerRight di React Navigation.
            .toolbar {
                Button(action: { showFilter = true }) {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                }
            }

            // Kombinasi STACK + SHEET dalam satu screen:
            // toolbar memicu sheet, sheet menampilkan modal FilterView.
            .sheet(isPresented: $showFilter) {
                FilterView()
            }
        }
    }
}

#Preview {
    ExploreNavigation()
}
