//
//  ProgrammaticNavView.swift
//  NavigationLab
//
//  Created by M Yunus on 05/08/26.
//

import SwiftUI

// ProgrammaticNavView = demo navigasi yang dipicu dari LOGIC (bukan tap link).
// ~ Analog dengan navigation.navigate() yang dipanggil dari handler/useEffect.
struct ProgrammaticNavView: View {

    // NavigationPath = array nilai route yang merepresentasikan STACK.
    // ~ Analog dengan navigationState.routes di React Navigation.
    // Karena path jadi STATE eksplisit, navigasi bisa dipicu dari mana saja
    // (button, response API, timer, deep link, dll).
    @State private var path = NavigationPath()

    var body: some View {

        // NavigationStack(path: $path) → stack TERBINDING ke @State path.
        // Setiap perubahan pada path → SwiftUI sync otomatis (push/pop).
        NavigationStack(path: $path) {
            VStack(spacing: 20) {
                Button("Go to Step 1") {
                    path.append(Step.one)   // push 1 screen
                }

                Button("Go to Step 2") {
                    path.append(Step.two)
                }

                // DEEP LINK: push BANYAK screen sekaligus.
                // ~ Analog dengan melakukan beberapa navigate beruntun.
                Button("Deep link: Step 1 → 2 → 3") {
                    path.append(Step.one)
                    path.append(Step.two)
                    path.append(Step.three)
                }
            }
            .navigationTitle("Programmatic Nav")

            // REGISTER Step → StepView, dan pass $path ke child supaya
            // StepView juga bisa mengontrol stack (push next / pop to root).
            .navigationDestination(for: Step.self) { step in
                StepView(step: step, path: $path)
            }
        }
    }
}

#Preview {
    ProgrammaticNavView()
}
