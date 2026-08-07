//
//  StateDemoNavigation.swift
//  NavigationLab
//
//  Created by M Yunus on 06/08/26.
//

import SwiftUI

// Entry point untuk tab State — list link ke semua demo.
// ~ Analog: Stack.Navigator dengan list menu utama.
struct StateDemoNavigation: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Local State") {
                    NavigationLink(value: "local") {
                        Label("@State (useState)", systemImage: "1.circle.fill")
                    }
                    NavigationLink(value: "binding") {
                        Label(
                            "@Binding (lift state up)",
                            systemImage: "2.circle.fill"
                        )
                    }
                }

                Section("External Store") {
                    NavigationLink(value: "observable") {
                        Label("@Observable Store", systemImage: "3.circle.fill")
                    }
                    NavigationLink(value: "environment") {
                        Label(
                            "@Environment (Context)",
                            systemImage: "4.circle.fill"
                        )
                    }
                }
            }
            .navigationTitle("State Management")
            .navigationDestination(for: String.self) { route in
                switch route {
                case "local":
                    LocalStateView()
                case "binding":
                    BindingDemoView()
                case "observable":
                    ObservableStoreView()
                case "environment":
                    EnvironmentDemoView()
                default:
                    Text("Not found")
                }
            }
        }
    }
}

#Preview {
    StateDemoNavigation()
}
