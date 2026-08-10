//
//  ComponentsDemoNavigation.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Entry point tab Components — menu ke semua demo custom components.
//
// Modul ini mengajarkan cara REUSE code di SwiftUI — pattern yang
// membuat kode scalable dan maintainable.
//
// ~ Analog React Native:
//   - ViewModifier     → custom hooks (useX) / HOC (withX)
//   - @ViewBuilder     → render props / children prop
//   - Generic View     → generic component <T extends X>
//   - View Extension   → utility functions / helper
//   - Custom styles    → styled-components / theme
// ============================================================================
struct ComponentsDemoNavigation: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Reusability Patterns") {
                    NavigationLink(value: "modifier") {
                        Label("ViewModifier (custom hook/HOC)", systemImage: "paintbrush")
                    }
                    NavigationLink(value: "viewbuilder") {
                        Label("@ViewBuilder (render props)", systemImage: "rectangle.and.pencil.and.ellipsis")
                    }
                    NavigationLink(value: "generic") {
                        Label("Generic Reusable View", systemImage: "square.on.square")
                    }
                    NavigationLink(value: "extension") {
                        Label("View Extension (utility)", systemImage: "wrench.and.screwdriver")
                    }
                }
            }
            .navigationTitle("Components")
            .navigationDestination(for: String.self) { route in
                switch route {
                case "modifier":    ViewModifierDemoView()
                case "viewbuilder": ViewBuilderDemoView()
                case "generic":     ReusableComponentView()
                case "extension":   ExtensionDemoView()
                default:            Text("Not found")
                }
            }
        }
    }
}

#Preview {
    ComponentsDemoNavigation()
}
