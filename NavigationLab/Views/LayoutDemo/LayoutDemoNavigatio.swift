//
//  LayoutDemoNavigatio.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// Entry point tab Layout — menu list ke semua demo layout.
struct LayoutDemoNavigation: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Container") {
                    NavigationLink(value: "stacks") {
                        Label("VStack / HStack / ZStack", systemImage: "rectangle.3.group")
                    }
                    NavigationLink(value: "frame") {
                        Label("Frame & Sizing", systemImage: "arrow.up.left.and.arrow.down.right")
                    }
                }
                Section("Content") {
                    NavigationLink(value: "grid") {
                        Label("LazyVGrid", systemImage: "grid")
                    }
                    NavigationLink(value: "scroll") {
                        Label("ScrollView & LazyStack", systemImage: "scroll")
                    }
                }
                Section("Layering") {
                    NavigationLink(value: "overlay") {
                        Label("Overlay & Background", systemImage: "square.on.square")
                    }
                    NavigationLink(value: "geometry") {
                        Label("GeometryReader & SafeArea", systemImage: "ruler")
                    }
                }
            }
            .navigationTitle("Layout & Container")
            .navigationDestination(for: String.self) { route in
                switch route {
                case "stacks":    StacksView()
                case "frame":     FrameSizingView()
                case "grid":      GridView()
                case "scroll":    ScrollLayoutView()
                case "overlay":   OverlayBackgroundView()
                case "geometry":  GeometryView()
                default:          Text("Not found")
                }
            }
        }
    }
}

#Preview {
    LayoutDemoNavigation()
}
