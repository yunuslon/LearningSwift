//
//  SearchableListView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo .searchable — search bar bawaan yang terintegrasi dengan NavigationStack.
//
// ~ Analog React Native:
//   - Custom SearchBar component di atas FlatList
//   - Atau react-navigation SearchBar (headerSearchBar)
//
// Di SwiftUI: cukup tambah `.searchable(text:)` ke view di dalam NavigationStack
// — search bar otomatis muncul di bawah navigation title (pull down untuk muncul).
// ============================================================================
struct SearchableListView: View {

    // Data dummy — dalam real app ini dari API/database.
    let allFruits = [
        "Apel", "Anggur", "Alpukat", "Belimbing", "Ceri",
        "Durian", "Jambu", "Jeruk", "Kiwi", "Lemon",
        "Mangga", "Manggis", "Melon", "Nanas", "Pepaya",
        "Pisang", "Rambutan", "Salak", "Semangka", "Strawberry"
    ]

    // State untuk teks search.
    // ~ Analog: const [searchText, setSearchText] = useState("")
    @State private var searchText = ""

    // Computed: filter berdasarkan teks search.
    // ~ Analog: useMemo(() => fruits.filter(...), [searchText])
    var filteredFruits: [String] {
        if searchText.isEmpty {
            return allFruits
        }
        // localizedCaseInsensitiveContains = case-insensitive search.
        // ~ Analog: item.toLowerCase().includes(query.toLowerCase())
        return allFruits.filter {
            $0.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        List {
            // --- Hasil pencarian ---
            Section("Buah (\(filteredFruits.count) hasil)") {
                ForEach(filteredFruits, id: \.self) { fruit in
                    HStack {
                        Image(systemName: "leaf.fill")
                            .foregroundStyle(.green)
                        Text(fruit)
                    }
                }
            }

            // --- Penjelasan ---
            Section("Cara kerja") {
                Text("• .searchable(text: $searchText) di view")
                Text("• SwiftUI otomatis tampilkan search bar")
                Text("• Pull down di list untuk memunculkan")
                Text("• Filter dilakukan manual di computed property")
                Text("• placement: .navigationBarDrawer(displayMode:)")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        // .searchable = tambah search bar otomatis.
        // `text:` = binding ke state teks search.
        // `prompt:` = placeholder text.
        // ~ Analog: <SearchBar placeholder="Cari buah..." value={searchText} onChangeText={setSearchText} />
        .searchable(text: $searchText, prompt: "Cari buah...")
        .navigationTitle("Searchable List")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        SearchableListView()
    }
}
