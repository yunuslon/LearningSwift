//
//  ContentView.swift
//  NavigationLab
//
//  Created by M Yunus on 04/08/26.
//

import SwiftUI

// ContentView adalah ROOT component aplikasi.
// ~ Analog dengan App.tsx / NavigationContainer + Tab.Navigator di React Navigation.
struct ContentView: View {

    // `body` = deskripsi deklaratif UI (bukan imperative seperti UIKit).
    // SwiftUI otomatis re-render `body` setiap kali ada state yang berubah.
    // ~ Analog dengan return JSX di React.
    var body: some View {

        // TabView = Tab.Navigator di React Navigation.
        // Menampilkan tab bar di bagian bawah layar untuk berpindah antar section.
        TabView {

            // Setiap TAB adalah "root screen" yang berdiri sendiri.
            // PENTING: tiap tab membungkus screen-nya dengan NavigationStack SENDIRI.
            // ~ Analog: tiap tab punya Stack.Navigator sendiri di React Navigation.
            AuthDemoNavigation()
                .tabItem {
                    Image(systemName: "lock.shield")
                    Text("Auth")
                }

            RealtimeDemoNavigation()
                .tabItem {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                    Text("Realtime")
                }
            FeedbackDemoNavigation()
                .tabItem {
                    Image(systemName: "bubble.left.and.exclamationmark.bubble.right")
                    Text("Feedback")
                }

            AnimationDemoNavigation()
                .tabItem {
                    Image(systemName: "sparkles")
                    Text("Animate")
                }

            ComponentsDemoNavigation()
                .tabItem {
                    Image(systemName: "puzzlepiece")
                    Text("Components")
                }
            LayoutDemoNavigation()
                .tabItem {
                    Image(systemName: "rectangle.3.group")
                    Text("Layout")
                }
            NetworkDemoNavigation()
                .tabItem {
                    Image(systemName: "network")
                    Text("Network")
                }
            HomeNavigation()
                // .tabItem mendefinisikan icon + label di tab bar.
                // ~ Analog dengan tabBarIcon + tabBarLabel.
                .tabItem {
                    // SF Symbols = icon bawaan Apple (systemName).
                    Image(systemName: "house.fill")
                    Text("Home")
                }

            StorageDemoNavigation()
                .tabItem {
                    Image(systemName: "internaldrive")
                    Text("Storage")
                }

            ExploreNavigation()
                .tabItem {
                    Image(systemName: "safari.fill")
                    Text("Explore")
                }

            ItemListView()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Items")
                }

            SheetDemoView()
                .tabItem {
                    Image(
                        systemName: "rectangle.portrait.on.rectangle.portrait"
                    )
                    Text("Sheets")
                }

            ProgrammaticNavView()
                .tabItem {
                    Image(systemName: "arrow.triangle.branch")
                    Text("Nav Demo")
                }

            StateDemoNavigation()
                .tabItem {
                    Image(systemName: "cpu")
                    Text("State")
                }

            ListFormDemoNavigation()
                .tabItem {
                    Image(systemName: "list.bullet.rectangle")
                    Text("List/Form")
                }

        }
    }
}

// #Preview = live preview di Xcode canvas.
// ~ Analog dengan preview/storybook component di RN.
#Preview {
    ContentView()
}
