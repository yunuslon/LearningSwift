//
//  AnimationDemoNavigation.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Entry point tab Animation — menu ke semua demo animasi.
//
// Konsep animasi di SwiftUI sangat berbeda dari React Native:
//   - RN: Animated API / Reanimated (imperative, manual interpolation)
//   - SwiftUI: DEKLARATIF — cukup ubah state, SwiftUI animasikan perubahan
//
// Tidak perlu:
//   - Animated.Value / useSharedValue
//   - Animated.timing / withTiming
//   - interpolate
//   - useAnimatedStyle
//
// Cukup: withAnimation { state = newValue } → SwiftUI handle sisanya.
// ============================================================================
struct AnimationDemoNavigation: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Dasar") {
                    NavigationLink(value: "basic") {
                        Label("withAnimation & .animation", systemImage: "wand.and.stars")
                    }
                    NavigationLink(value: "spring") {
                        Label("Spring & Timing Curves", systemImage: "water.waves")
                    }
                }
                Section("View Lifecycle") {
                    NavigationLink(value: "transition") {
                        Label("Transition (masuk/keluar)", systemImage: "arrow.left.arrow.right")
                    }
                }
                Section("Advanced") {
                    NavigationLink(value: "matched") {
                        Label("matchedGeometryEffect", systemImage: "arrow.triangle.swap")
                    }
                }
            }
            .navigationTitle("Animation")
            .navigationDestination(for: String.self) { route in
                switch route {
                case "basic":      BasicAnimationView()
                case "spring":     SpringAnimationView()
                case "transition": TransitionDemoView()
                case "matched":    MatchedGeometryView()
                default:           Text("Not found")
                }
            }
        }
    }
}

#Preview {
    AnimationDemoNavigation()
}
