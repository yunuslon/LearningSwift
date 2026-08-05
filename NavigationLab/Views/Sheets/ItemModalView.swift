//
//  ItemModalView.swift
//  NavigationLab
//
//  Created by M Yunus on 04/08/26.
//

import SwiftUI

// ItemModalView = modal yang menampilkan data spesifik.
// Dipresentasikan via .sheet(item:) dari parent — data di-passing saat tampil.
struct ItemModalView: View {

    // Data yang dipilih untuk ditampilkan di modal.
    let item: Item

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            Text(item.title)
                .font(.title)
            Text(item.subtitle)

            Button("Close") {
                dismiss()
            }
        }
    }
}
