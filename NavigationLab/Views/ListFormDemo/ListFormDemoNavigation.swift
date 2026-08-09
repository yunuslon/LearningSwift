//
//  ListFormDemoNavigation.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// Entry point tab List & Form — menu ke semua demo.
struct ListFormDemoNavigation: View {
    var body: some View {
        NavigationStack {
            List {
                Section("List Patterns") {
                    NavigationLink(value: "swipe") {
                        Label("Swipe Actions", systemImage: "hand.draw")
                    }
                    NavigationLink(value: "search") {
                        Label("Searchable List", systemImage: "magnifyingglass")
                    }
                    NavigationLink(value: "edit") {
                        Label("Edit Mode (reorder + delete)", systemImage: "pencil")
                    }
                }
                Section("Form") {
                    NavigationLink(value: "form") {
                        Label("Form (input controls)", systemImage: "doc.text")
                    }
                }
            }
            .navigationTitle("List & Form")
            .navigationDestination(for: String.self) { route in
                switch route {
                case "swipe":  SwipeActionsView()
                case "search": SearchableListView()
                case "edit":   EditableListView()
                case "form":   FormDemoView()
                default:       Text("Not found")
                }
            }
        }
    }
}

#Preview {
    ListFormDemoNavigation()
}
