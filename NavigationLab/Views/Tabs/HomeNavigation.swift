//
//  HomeNavigation.swift
//  NavigationLab
//
//  Created by M Yunus on 05/08/26.
//

import SwiftUI

// HomeNavigation = root screen tab Home: List + navigationDestination.
// Ini pola NESTED NAVIGATION: TabView > NavigationStack > screens.
struct HomeNavigation: View {

    // Stack state dimiliki PER-TAB (terisolasi antar tab).
    // ~ Analog: tiap tab punya Stack.Navigator sendiri di React Navigation.
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            List {

                // Section = grup dengan header di dalam List.
                // ~ Analog dengan SectionList di RN.
                Section("Recent Items") {

                    // ForEach(1...5, id: \.self) = loop dari range 1 sampai 5.
                    ForEach(1...5, id: \.self) { index in
                        NavigationLink(value: index) {
                            // Label = icon + teks dalam satu baris.
                            Label("Item \(index)", systemImage: "doc.fill")
                        }
                    }
                }
            }
            .navigationTitle("Home")

            // REGISTER: nilai Int → HomeDetailView.
            // Bukti bahwa navigationDestination bisa untuk TIPE APAPUN yang Hashable
            // (Int, String, struct, enum, dll) — selama konsisten dengan tipe nilai link.
            .navigationDestination(for: Int.self) { id in
                HomeDetailView(itemId: id)
            }
        }
    }
}

#Preview {
    HomeNavigation()
}
