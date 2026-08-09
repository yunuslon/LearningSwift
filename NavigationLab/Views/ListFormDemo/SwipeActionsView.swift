//
//  SwipeActionsView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo swipeActions — gesture swipe di List row untuk aksi cepat.
//
// ~ Analog React Native:
//   - react-native-gesture-handler Swipeable
//   - renderRightActions / renderLeftActions
//   - FlatList + swipe-to-delete
//
// SwiftUI: cukup tambahkan .swipeActions {} ke row — otomatis muncul.
// ============================================================================
struct SwipeActionsView: View {

    // State: array item yang bisa dihapus/dimodifikasi.
    // ~ Analog: const [items, setItems] = useState([...])
    @State private var items = [
        "Beli kopi", "Review PR", "Meeting standup",
        "Push code", "Deploy staging", "Code review"
    ]

    // State untuk demo "flag" — item yang ditandai.
    @State private var flaggedItems: Set<String> = []

    var body: some View {
        List {
            // ============================================================
            // SECTION 1: Trailing swipe (kanan ke kiri) — paling umum
            // ~ Analog: renderRightActions di Swipeable RN
            // ============================================================
            Section("Trailing swipe (kanan → kiri)") {
                ForEach(items, id: \.self) { item in
                    HStack {
                        // Icon flag kalau ditandai
                        if flaggedItems.contains(item) {
                            Image(systemName: "flag.fill")
                                .foregroundStyle(.orange)
                                .font(.caption)
                        }
                        Text(item)
                    }
                    // .swipeActions(edge:) = aksi saat swipe dari sisi tertentu.
                    // edge: .trailing = swipe dari KANAN ke kiri (default).
                    // ~ Analog: renderRightActions={() => [...buttons]}
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        // Tombol DELETE — role: .destructive = merah + full swipe = hapus
                        // `allowsFullSwipe: true` = swipe penuh langsung trigger aksi pertama.
                        // ~ Analog: swipe penuh = auto-delete di iOS Mail app.
                        Button(role: .destructive) {
                            withAnimation {
                                items.removeAll { $0 == item }
                            }
                        } label: {
                            Label("Hapus", systemImage: "trash")
                        }

                        // Tombol kedua (muncul setelah tombol pertama)
                        Button {
                            toggleFlag(item)
                        } label: {
                            Label(
                                flaggedItems.contains(item) ? "Unflag" : "Flag",
                                systemImage: flaggedItems.contains(item) ? "flag.slash" : "flag"
                            )
                        }
                        // .tint = warna tombol swipe
                        .tint(.orange)
                    }
                }
            }

            // ============================================================
            // SECTION 2: Leading swipe (kiri ke kanan)
            // ~ Analog: renderLeftActions di Swipeable RN
            // ============================================================
            Section("Leading swipe (kiri → kanan)") {
                ForEach(["Email 1", "Email 2", "Email 3"], id: \.self) { item in
                    Text(item)
                        // edge: .leading = swipe dari KIRI ke kanan
                        .swipeActions(edge: .leading) {
                            Button {
                                // Aksi "Read"
                            } label: {
                                Label("Read", systemImage: "envelope.open")
                            }
                            .tint(.blue)

                            Button {
                                // Aksi "Archive"
                            } label: {
                                Label("Archive", systemImage: "archivebox")
                            }
                            .tint(.purple)
                        }
                }
            }

            // ============================================================
            // SECTION 3: Penjelasan
            // ============================================================
            Section("Catatan") {
                Text("• .swipeActions(edge: .trailing) = kanan ke kiri")
                Text("• .swipeActions(edge: .leading) = kiri ke kanan")
                Text("• allowsFullSwipe: true = swipe penuh trigger aksi pertama")
                Text("• role: .destructive = tombol merah")
                Text("• .tint(.color) = warna tombol custom")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .navigationTitle("Swipe Actions")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func toggleFlag(_ item: String) {
        if flaggedItems.contains(item) {
            flaggedItems.remove(item)
        } else {
            flaggedItems.insert(item)
        }
    }
}

#Preview {
    NavigationStack {
        SwipeActionsView()
    }
}
