//
//  AuthDemoNavigation.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import SwiftUI

// ============================================================================
// AuthDemoNavigation — entry point tab Auth.
//
// Struktur:
//   - "Auth Flow" → demo login/logout full flow (conditional rendering)
//   - "Keychain API" → demo standalone Keychain save/load/delete
//
// AuthStore diinject di sini (root level) agar semua child bisa akses.
// ============================================================================
struct AuthDemoNavigation: View {

    // AuthStore DIMILIKI di sini, diinject ke seluruh tab.
    @State private var authStore = AuthStore()

    var body: some View {
        NavigationStack {
            List {
                Section("Authentication") {
                    NavigationLink(value: "authflow") {
                        Label("Auth Flow (Login/Logout)", systemImage: "person.badge.key")
                    }
                }
                Section("Secure Storage") {
                    NavigationLink(value: "keychain") {
                        Label("Keychain API Demo", systemImage: "key.fill")
                    }
                }

                Section("Info") {
                    if authStore.isAuthenticated {
                        Label("Status: Logged In ✅", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    } else {
                        Label("Status: Not Logged In", systemImage: "xmark.circle")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Auth & Keychain")
            .navigationDestination(for: String.self) { route in
                switch route {
                case "authflow":
                    AuthFlowView()
                case "keychain":
                    KeychainDemoView()
                default:
                    Text("Not found")
                }
            }
        }
        .environment(authStore)
    }
}

#Preview {
    AuthDemoNavigation()
}
