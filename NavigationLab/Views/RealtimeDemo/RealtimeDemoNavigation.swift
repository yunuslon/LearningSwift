//
//  RealtimeDemoNavigation.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import SwiftUI

// ============================================================================
// Entry point tab Realtime — demo AsyncStream & real-time data patterns.
//
// Level 3 Architecture konsep utama:
//   - AsyncStream = Observable/EventEmitter untuk streaming data
//   - SPM Package = modular code (CoreNetwork sebagai contoh)
//   - Consumer pattern: `for await value in stream { updateUI(value) }`
// ============================================================================
struct RealtimeDemoNavigation: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Real-time Data") {
                    NavigationLink(value: "pricestream") {
                        Label("Price Stream (AsyncStream)", systemImage: "chart.line.uptrend.xyaxis")
                    }
                }
                Section("Info") {
                    NavigationLink(value: "architecture") {
                        Label("Level 3 Architecture Info", systemImage: "building.2")
                    }
                }
            }
            .navigationTitle("Realtime & Modules")
            .navigationDestination(for: String.self) { route in
                switch route {
                case "pricestream":
                    PriceStreamView()
                case "architecture":
                    ArchitectureInfoView()
                default:
                    Text("Not found")
                }
            }
        }
    }
}

#Preview {
    RealtimeDemoNavigation()
}
