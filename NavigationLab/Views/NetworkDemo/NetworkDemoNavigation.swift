//
//  NetworkDemoNavigation.swift
//  NavigationLab
//
//  Created by M Yunus on 09/08/26.
//

import SwiftUI

// ============================================================================
// Entry point tab Network — menu list ke semua demo networking.
//
// Pola identik dengan tab lain (StorageDemoNavigation, StateDemoNavigation):
//   - NavigationStack di level tab (stack terluar)
//   - NavigationLink(value:) untuk push
//   - .navigationDestination(for: String.self) untuk register route
//
// PENTING (aturan dari modul Navigation):
//   - Destination view (PostListView, UserListView) TIDAK boleh punya
//     NavigationStack sendiri — nanti jadi nested stack = bug.
//   - Di sini hanya ada 1 NavigationStack untuk seluruh tab.
// ============================================================================
struct NetworkDemoNavigation: View {
    var body: some View {
        // NavigationStack = container navigasi milik tab ini.
        NavigationStack {
            // List = menu utama dengan section.
            List {
                Section("GET Request") {
                    // NavigationLink(value:) = push dengan value String.
                    // Value dicocokkan di .navigationDestination di bawah.
                    NavigationLink(value: "posts") {
                        Label("Posts List + Detail", systemImage: "doc.text")
                    }
                    NavigationLink(value: "users") {
                        Label("Users List", systemImage: "person.2")
                    }
                }
            }
            .navigationTitle("Networking")

            // Register routes: value String → destination View.
            // Wajib ada agar NavigationLink(value:) bisa bekerja.
            // ~ Analog: <Stack.Screen name="posts" component={PostListScreen} />
            .navigationDestination(for: String.self) { route in
                switch route {
                case "posts":
                    PostListView()
                case "users":
                    UserListView()
                default:
                    Text("Not found")
                }
            }
        }
    }
}

#Preview {
    NetworkDemoNavigation()
}
