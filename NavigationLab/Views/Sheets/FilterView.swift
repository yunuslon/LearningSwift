//
//  FilterView.swift
//  NavigationLab
//
//  Created by M Yunus on 04/08/26.
//

import SwiftUI

// FilterView = modal yang di-wrap NavigationStack sendiri.
// Pola umum: modal yang butuh navigation bar + toolbar (tombol Done).
struct FilterView: View {

    @Environment(\.dismiss) private var dismiss

    var body: some View {

        // NavigationStack di dalam sheet → memberi title bar & back/button placement.
        // (tanpa ini, konten sheet tampil polos tanpa navigation bar).
        NavigationStack {
            Text("Filter options here")
                .navigationTitle("Filters")

                // .toolbar = tombol di navigation bar.
                // ~ Analog dengan headerRight di React Navigation.
                .toolbar {
                    Button("Done") { dismiss() }
                }
        }
    }
}

#Preview {
    FilterView()
}
