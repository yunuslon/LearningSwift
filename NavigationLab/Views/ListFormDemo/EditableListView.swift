//
//  EditableListView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo Edit Mode — reorder, multi-select delete, EditButton.
//
// ~ Analog React Native:
//   - Reorder: react-native-draggable-flatlist
//   - Multi-delete: FlatList + manual selection state + toolbar
//   - Edit button: custom header button yang toggle mode
//
// Di SwiftUI: `.onMove`, `.onDelete`, `EditButton()` + `editMode` built-in.
// ============================================================================
struct EditableListView: View {

    // Data yang bisa diubah — urutan dan isi.
    @State private var tasks = [
        "Design wireframe",
        "Setup project",
        "Implement auth",
        "Build dashboard",
        "Write tests",
        "Deploy production"
    ]

    // Selection state untuk multi-select (Set of identifiers).
    // ~ Analog: const [selected, setSelected] = useState<Set<string>>(new Set())
    @State private var selection = Set<String>()

    var body: some View {
        List(selection: $selection) {
            // `selection:` = enable multi-select mode saat edit aktif.
            // Item yang di-tap dalam edit mode otomatis masuk/keluar `selection`.

            Section("Tasks (drag untuk reorder)") {
                ForEach(tasks, id: \.self) { task in
                    HStack {
                        Image(systemName: selection.contains(task) ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(selection.contains(task) ? .blue : .gray)
                        Text(task)
                    }
                }
                // .onDelete = swipe-to-delete (1 item).
                // IndexSet = posisi item yang dihapus.
                // ~ Analog: custom swipe-to-delete di FlatList.
                .onDelete(perform: deleteTasks)
                // .onMove = drag-to-reorder.
                // source: IndexSet (dari mana), destination: Int (ke mana).
                // ~ Analog: react-native-draggable-flatlist onDragEnd.
                .onMove(perform: moveTasks)
            }

            // --- Info panel ---
            if !selection.isEmpty {
                Section {
                    Text("\(selection.count) item dipilih")
                        .foregroundStyle(.blue)
                    Button("Hapus yang dipilih", role: .destructive) {
                        withAnimation {
                            tasks.removeAll { selection.contains($0) }
                            selection.removeAll()
                        }
                    }
                }
            }

            Section("Catatan") {
                Text("• EditButton() toggle mode edit (bawaan Apple)")
                Text("• .onDelete → swipe hapus 1 item")
                Text("• .onMove → drag reorder")
                Text("• List(selection:) → multi-select saat edit mode")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .navigationTitle("Editable List")
        .navigationBarTitleDisplayMode(.inline)
        // EditButton() = tombol bawaan Apple yang toggle edit mode.
        // Otomatis ganti teks "Edit" ↔ "Done".
        // ~ Analog: headerRight={() => <Button title={isEditing ? "Done" : "Edit"} />}
        .toolbar {
            EditButton()
        }
    }

    // DELETE — hapus di posisi tertentu
    private func deleteTasks(at offsets: IndexSet) {
        tasks.remove(atOffsets: offsets)
    }

    // MOVE — pindahkan item dari source ke destination
    private func moveTasks(from source: IndexSet, to destination: Int) {
        tasks.move(fromOffsets: source, toOffset: destination)
    }
}

#Preview {
    NavigationStack {
        EditableListView()
    }
}
