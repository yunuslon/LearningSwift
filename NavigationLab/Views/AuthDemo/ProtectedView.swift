//
//  ProtectedView.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import SwiftUI

// ============================================================================
// ProtectedView — screen yang HANYA bisa diakses kalau sudah login.
//
// ~ Analog React Native:
//   - Protected route / auth guard
//   - Navigasi berdasarkan auth state:
//     if (!isLoggedIn) return <LoginScreen />
//     return <HomeScreen />
//
// Di SwiftUI, "protected route" = conditional rendering berdasarkan
// AuthStore.state. Tidak ada router guard — cukup switch di view.
// ============================================================================
struct ProtectedView: View {

    // AuthStore dari environment.
    @Environment(AuthStore.self) private var authStore

    var body: some View {
        VStack(spacing: 24) {
            // --- User Info ---
            if let user = authStore.currentUser {
                VStack(spacing: 12) {
                    // Avatar placeholder
                    Circle()
                        .fill(Color.blue.opacity(0.2))
                        .frame(width: 80, height: 80)
                        .overlay {
                            Text(String(user.name.prefix(1)).uppercased())
                                .font(.title)
                                .bold()
                                .foregroundStyle(.blue)
                        }

                    Text(user.name)
                        .font(.title2)
                        .bold()
                    Text(user.email)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Divider()

            // --- Protected Content ---
            VStack(alignment: .leading, spacing: 12) {
                Label("Dashboard", systemImage: "chart.bar.fill")
                Label("Settings", systemImage: "gearshape.fill")
                Label("Notifications", systemImage: "bell.fill")
                Label("API Data (with token)", systemImage: "network")
            }
            .font(.body)
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.systemGray6))
            .cornerRadius(12)

            // --- Token Info ---
            if let token = authStore.getToken() {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Token tersimpan di Keychain:")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(token.prefix(20) + "...")
                        .font(.system(.caption2, design: .monospaced))
                        .foregroundStyle(.blue)
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(8)
            }

            Spacer()

            // --- Logout Button ---
            Button(role: .destructive) {
                authStore.logout()
            } label: {
                HStack {
                    Image(systemName: "rectangle.portrait.and.arrow.right")
                    Text("Logout")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }
            .buttonStyle(.bordered)
            .tint(.red)
        }
        .padding(24)
        .navigationTitle("Protected")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    let store = AuthStore()
    NavigationStack {
        ProtectedView()
    }
    .environment(store)
    .task {
        await store.login(email: "demo@test.com", password: "123456")
    }
}
