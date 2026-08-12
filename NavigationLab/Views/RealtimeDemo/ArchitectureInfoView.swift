//
//  ArchitectureInfoView.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import SwiftUI

// ============================================================================
// ArchitectureInfoView — informasi tentang Level 3 Architecture.
// View ini hanya menampilkan dokumentasi — tidak ada interaksi.
// ============================================================================
struct ArchitectureInfoView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                // === SPM Modular ===
                GroupBox("SPM (Swift Package Manager) — Multi-Module") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Setiap fitur / layer = package terpisah:")
                            .bold()
                        Text("""
                        Packages/
                        ├── CoreNetwork/     → HTTP client, WebSocket
                        ├── CoreUI/          → Shared components
                        ├── FeatureAuth/     → Login, register, token
                        ├── FeaturePosts/    → Posts CRUD
                        └── FeatureTrading/  → Real-time trading
                        """)
                        .font(.system(.caption, design: .monospaced))

                        Divider()

                        Text("Keuntungan:")
                            .bold()
                        Text("• Build time cepat (incremental per package)")
                        Text("• Tim paralel (1 package = 1 squad)")
                        Text("• Test isolation (test per package)")
                        Text("• Reuse lintas project")
                        Text("• Clear boundaries (public API per package)")
                    }
                    .font(.caption)
                }

                // === AsyncStream ===
                GroupBox("AsyncStream — Real-time Data Pattern") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("AsyncStream = Observable/EventEmitter untuk Swift")
                            .bold()
                        Text("""
                        // Producer (emit values seiring waktu)
                        var prices: AsyncStream<Price> {
                            AsyncStream { continuation in
                                // emit data...
                                continuation.yield(price)
                            }
                        }
                        
                        // Consumer (subscribe)
                        .task {
                            for await price in simulator.prices {
                                updateUI(price)
                            }
                        }
                        """)
                        .font(.system(.caption2, design: .monospaced))

                        Divider()

                        Text("Analog RN:")
                            .bold()
                        Text("• socket.io: socket.on('event', handler)")
                        Text("• RxJS: observable$.subscribe(handler)")
                        Text("• EventSource: new EventSource(url).onmessage")
                    }
                    .font(.caption)
                }

                // === WebSocket ===
                GroupBox("WebSocket — Bidirectional Communication") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("URLSessionWebSocketTask (bawaan Apple)")
                            .bold()
                        Text("""
                        let client = WebSocketClient(url: wsURL)
                        
                        // Receive (stream)
                        for await message in client.messages {
                            handle(message)
                        }
                        
                        // Send
                        client.send(message: "subscribe:AAPL")
                        
                        // Disconnect
                        client.disconnect()
                        """)
                        .font(.system(.caption2, design: .monospaced))

                        Divider()

                        Text("Use case: harga saham, chat, notifikasi live")
                    }
                    .font(.caption)
                }

                // === Migration Path ===
                GroupBox("Migration Path ke Production") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Dari NavigationLab → Production App:")
                            .bold()
                        Text("1. Buat Xcode project baru (clean)")
                        Text("2. Add Packages/ sebagai local SPM dependency")
                        Text("3. Main app = thin shell (import packages)")
                        Text("4. Feature per package (FeatureAuth, FeatureHome, ...)")
                        Text("5. Shared UI di CoreUI package")
                        Text("6. CI/CD: test per-package, build main app")
                    }
                    .font(.caption)
                }

                // === Level comparison ===
                GroupBox("Architecture Levels — Recap") {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("L1").bold().frame(width: 25)
                            Text("MVVM + Protocol + DI + Test")
                        }
                        HStack {
                            Text("L2").bold().frame(width: 25)
                            Text("+ Coordinator + Container + Token Refresh")
                        }
                        HStack {
                            Text("L3").bold().frame(width: 25)
                            Text("+ Multi-module SPM + AsyncStream + WebSocket")
                        }
                        Divider()
                        Text("L1 = freelance/startup kecil")
                        Text("L2 = startup menengah / perusahaan")
                        Text("L3 = fintech / super app / tim besar (MIFX)")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
            .padding()
        }
        .navigationTitle("Architecture L3")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        ArchitectureInfoView()
    }
}
