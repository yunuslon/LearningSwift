//
//  FeedbackDemoNavigation.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Entry point tab Feedback — menu ke semua demo feedback UI.
//
// Pola identik dengan tab lain:
//   - NavigationStack di level tab
//   - NavigationLink(value:) untuk push
//   - .navigationDestination(for: String.self) register route
// ============================================================================
struct FeedbackDemoNavigation: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Dialog") {
                    NavigationLink(value: "alert") {
                        Label("Alert & confirmationDialog", systemImage: "exclamationmark.bubble")
                    }
                }
                Section("Loading") {
                    NavigationLink(value: "loading") {
                        Label("ProgressView & Skeleton", systemImage: "hourglass")
                    }
                }
                Section("Feedback") {
                    NavigationLink(value: "toast") {
                        Label("Toast / Snackbar (custom)", systemImage: "bubble.left")
                    }
                }
            }
            .navigationTitle("Feedback UI")
            .navigationDestination(for: String.self) { route in
                switch route {
                case "alert":   AlertDemoView()
                case "loading": LoadingDemoView()
                case "toast":   ToastDemoView()
                default:        Text("Not found")
                }
            }
        }
    }
}

#Preview {
    FeedbackDemoNavigation()
}
