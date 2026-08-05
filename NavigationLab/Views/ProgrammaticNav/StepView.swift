//
//  StepView.swift
//  NavigationLab
//
//  Created by M Yunus on 04/08/26.
//

import SwiftUI

// StepView = screen di dalam programmatic navigation flow.
// Menerima @Binding path sehingga bisa mengontrol stack dari child.
struct StepView: View {

    let step: Step

    // @Binding = REFERENSI ke state milik view LAIN (parent).
    // ~ Analog dengan prop callback / setter yang di-passing ke child di React.
    // `path` di sini adalah state yang SAMA dengan milik ProgrammaticNavView.
    // Perubahan di child langsung terlihat di parent (dan sebaliknya).
    @Binding var path: NavigationPath

    var body: some View {
        VStack(spacing: 20) {
            Text(step.rawValue)
                .font(.largeTitle)

            // PROGRAMMATIC PUSH: append nilai ke path.
            // ~ Analog dengan navigation.navigate('Screen').
            Button("Push next step") {
                switch step {
                case .one: path.append(Step.two)
                case .two: path.append(Step.three)
                case .three: break   // sudah di ujung stack, tidak ada next
                }
            }

            // RESET path = popToTop() di React Navigation.
            // Mengosongkan seluruh stack → kembali ke root.
            Button("Pop to root") {
                path = NavigationPath()
            }
        }
        .navigationTitle(step.rawValue)
    }
}
