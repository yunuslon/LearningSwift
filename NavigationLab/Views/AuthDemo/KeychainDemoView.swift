//
//  KeychainDemoView.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import SwiftUI

// ============================================================================
// KeychainDemoView — demo langsung KeychainService API (save/load/delete/exists).
//
// View ini TERPISAH dari auth flow — murni untuk belajar bagaimana
// Keychain bekerja secara langsung (tanpa abstraksi AuthStore).
//
// ~ Analog: screen untuk test SecureStore API secara manual di RN.
// ============================================================================
struct KeychainDemoView: View {

    @State private var key = "test_key"
    @State private var value = ""
    @State private var loadedValue = ""
    @State private var statusMessage = ""
    @State private var keyExists = false

    var body: some View {
        Form {
            // === SECTION 1: Save ===
            Section("Save ke Keychain") {
                TextField("Key", text: $key)
                TextField("Value (token/password)", text: $value)
                Button("Save") {
                    let success = KeychainService.save(value, forKey: key)
                    statusMessage = success
                        ? "✅ Saved '\(key)' ke Keychain"
                        : "❌ Gagal save"
                    checkKey()
                }
                .disabled(key.isEmpty || value.isEmpty)
            }

            // === SECTION 2: Load ===
            Section("Load dari Keychain") {
                Button("Load '\(key)'") {
                    if let loaded = KeychainService.load(forKey: key) {
                        loadedValue = loaded
                        statusMessage = "✅ Loaded: \(loaded)"
                    } else {
                        loadedValue = ""
                        statusMessage = "❌ Key '\(key)' tidak ditemukan"
                    }
                }

                if !loadedValue.isEmpty {
                    HStack {
                        Text("Value:")
                        Text(loadedValue)
                            .font(.system(.body, design: .monospaced))
                            .foregroundStyle(.blue)
                    }
                }
            }

            // === SECTION 3: Delete ===
            Section("Delete dari Keychain") {
                Button("Delete '\(key)'", role: .destructive) {
                    let success = KeychainService.delete(forKey: key)
                    statusMessage = success
                        ? "✅ Deleted '\(key)'"
                        : "❌ Gagal delete"
                    loadedValue = ""
                    checkKey()
                }
            }

            // === SECTION 4: Exists ===
            Section("Check Exists") {
                HStack {
                    Text("Key '\(key)' exists:")
                    Text(keyExists ? "YES ✅" : "NO ❌")
                        .foregroundStyle(keyExists ? .green : .red)
                }
                Button("Refresh") { checkKey() }
            }

            // === Status ===
            if !statusMessage.isEmpty {
                Section("Status") {
                    Text(statusMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            // === Penjelasan ===
            Section("Cara kerja") {
                VStack(alignment: .leading, spacing: 6) {
                    Text("• Keychain = encrypted storage (hardware-protected)")
                    Text("• Data tetap ada setelah app dihapus & install ulang")
                    Text("• Cocok untuk: token, password, API key")
                    Text("• JANGAN untuk: preferences, flags (pakai UserDefaults)")
                    Text("• API asli sangat verbose → kita buat wrapper")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Keychain API")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { checkKey() }
    }

    private func checkKey() {
        keyExists = KeychainService.exists(forKey: key)
    }
}

#Preview {
    NavigationStack {
        KeychainDemoView()
    }
}
