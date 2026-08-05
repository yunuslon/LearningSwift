//
//  SimpleModalView.swift
//  NavigationLab
//
//  Created by M Yunus on 04/08/26.
//

import SwiftUI

// SimpleModalView = modal paling sederhana (tanpa data).
// Dipresentasikan via .sheet(isPresented:) dari parent.
struct SimpleModalView: View {

    // @Environment(\.dismiss) = akses ke fungsi dismiss bawaan SwiftUI.
    // ~ Analog dengan navigation.goBack() di React Navigation.
    // Environment = mekanisme dependency injection global bawaan SwiftUI
    // (view otomatis menerima konteks dari lingkungannya — tidak perlu manual).
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            Text("This is a modal!")
                .font(.title)

            Button("Dismiss") {
                dismiss()   // Menutup sheet → ~ navigation.goBack()
            }
        }
    }
}
