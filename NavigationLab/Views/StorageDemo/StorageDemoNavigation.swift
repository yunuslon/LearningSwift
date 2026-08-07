//
//  StorageDemoNavigation.swift
//  NavigationLab
//
//  Created by M Yunus on 07/08/26.
//

import SwiftData
import SwiftUI

// ============================================================================
// Entry point untuk tab Storage — NavigationStack + menu list ke semua demo.
// ~ Analog: Stack.Navigator dengan HomeScreen berisi list menu.
//
// Pola sama dengan StateDemoNavigation:
//   - NavigationStack di level tab (paling luar)
//   - NavigationLink(value:) untuk push
//   - .navigationDestination(for: String.self) untuk register routes
//
// PENTING: Destination view (AppStorageDemoView, CodableDemoView, TodoListView)
// TIDAK BOLEH punya NavigationStack sendiri — karena mereka sudah di-push
// ke dalam NavigationStack INI. Nested NavigationStack = bug.
// ============================================================================
struct StorageDemoNavigation: View {
    var body: some View {
        // NavigationStack = container navigasi untuk tab ini.
        // Semua push/pop terjadi di dalam stack ini.
        NavigationStack {
            // List = menu utama dengan section-section.
            List {
                // === Section 1: Key-Value (paling simpel) ===
                Section("Key-Value") {
                    // NavigationLink(value:) = push screen berdasarkan value.
                    // Value "appstorage" akan dicocokkan di .navigationDestination.
                    NavigationLink(value: "appstorage") {
                        Label("@AppStorage (UserDefaults)", systemImage: "1.circle.fill")
                    }
                }

                // === Section 2: Object encoding ===
                Section("Object") {
                    NavigationLink(value: "codable") {
                        Label("Codable + Service", systemImage: "2.circle.fill")
                    }
                }

                // === Section 3: Full database ===
                Section("Database") {
                    NavigationLink(value: "swiftdata") {
                        Label("SwiftData (Todo)", systemImage: "3.circle.fill")
                    }
                }
            }
            .navigationTitle("Data Storage")

            // Register routes: value String → destination View.
            // Ini WAJIB ada agar NavigationLink(value:) bisa bekerja.
            // ~ Analog: Stack.Screen name="appstorage" component={AppStorageDemoView}
            .navigationDestination(for: String.self) { route in
                switch route {
                case "appstorage":
                    AppStorageDemoView()
                case "codable":
                    CodableDemoView()
                case "swiftdata":
                    TodoListView()
                default:
                    Text("Not found")
                }
            }
        }
    }
}

#Preview {
    StorageDemoNavigation()
        // Preview juga butuh modelContainer karena TodoListView pakai @Query.
        .modelContainer(for: TodoItem.self, inMemory: true)
}
