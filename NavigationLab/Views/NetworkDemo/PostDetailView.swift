//
//  PostDetailView.swift
//  NavigationLab
//
//  Created by M Yunus on 09/08/26.
//

import SwiftUI

// ============================================================================
// PostDetailView — menampilkan detail 1 post.
// Data diterima langsung via NavigationLink (sudah di-fetch di list).
// ~ Analog: screen Detail yang menerima `route.params` di React Navigation.
// ============================================================================
struct PostDetailView: View {

    // Post diterima dari NavigationLink — sudah ada datanya (tidak perlu fetch ulang).
    // `let` = immutable prop. ~ Analog: props.post di React.
    let post: Post

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                // --- Header ---
                VStack(alignment: .leading, spacing: 8) {
                    Text(post.title.capitalized)
                        .font(.title2)
                        .bold()

                    // Label kecil: User ID asal post.
                    Label("User ID: \(post.userId)", systemImage: "person.circle")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Divider()

                // --- Body ---
                Text(post.body)
                    .font(.body)
                    .lineSpacing(6)     // jarak antar baris

                Divider()

                // --- Meta ---
                HStack {
                    Label("Post #\(post.id)", systemImage: "number")
                    Spacer()
                    Label("User \(post.userId)", systemImage: "person")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            .padding()
        }
        .navigationTitle("Detail Post")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        PostDetailView(post: Post(
            id: 1,
            userId: 1,
            title: "sunt aut facere repellat provident",
            body: "quia et suscipit suscipit recusandae consequuntur expedita"
        ))
    }
}
