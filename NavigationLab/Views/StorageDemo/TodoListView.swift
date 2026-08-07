//
//  TodoListView.swift
//  NavigationLab
//
//  Created by M Yunus on 07/08/26.
//

import SwiftData
import SwiftUI

// ============================================================================
// Demo SWIFTDATA — database lokal CRUD (Create, Read, Update, Delete).
// ~ ANALOG: Realm / WatermelonDB / SQLite di React Native,
//           tapi terintegrasi penuh dengan SwiftUI (auto re-render).
//
// SwiftData = framework Apple untuk persist data ke disk secara otomatis.
// Tidak perlu SQL query manual, semacam ORM yang embedded di SwiftUI.
//
// PENTING: View ini TIDAK punya NavigationStack sendiri karena ia dipush
// dari NavigationStack di StorageDemoNavigation. Kalau ditambah
// NavigationStack lagi (nested), akan menyebabkan bug:
// "A NavigationLink is presenting a value of type String but there is
// no matching navigationDestination declaration visible..."
// ============================================================================
struct TodoListView: View {

    // @Query = fetch semua TodoItem dari database SwiftData & AUTO re-render
    // setiap kali data berubah (insert, update, delete).
    // `sort:` = urutkan berdasarkan properti tertentu.
    // `order: .forward` = ascending (terlama di atas).
    // ~ Analog: realm.objects(TodoItem).sorted('createdAt', false)
    //           + listener notifikasi otomatis untuk re-render.
    @Query(sort: \TodoItem.createdAt, order: .forward)
    private var todos: [TodoItem]

    // @Environment(\.modelContext) = akses koneksi database dari environment.
    // modelContext diinject otomatis oleh .modelContainer(for:) di NavigationLabApp.
    // Digunakan untuk INSERT dan DELETE data.
    // ~ Analog: const realm = useRealm() di Realm React Native.
    @Environment(\.modelContext) private var modelContext

    // --- State lokal untuk form input ---
    // ~ Analog: const [newTitle, setNewTitle] = useState("")
    @State private var newTitle: String = ""
    // ~ Analog: const [searchText, setSearchText] = useState("")
    @State private var searchText: String = ""

    var body: some View {
        VStack {

            // === FORM TAMBAH TASK ===
            // HStack = susun horizontal (TextField + Button sejajar).
            HStack {
                // TextField untuk input judul task baru.
                // $newTitle = binding dua arah (ketik → update state).
                TextField("Task baru...", text: $newTitle)
                    .textFieldStyle(.roundedBorder)

                // Button disabled kalau input kosong (trim whitespace dulu).
                // .disabled() = analog `disabled={!value.trim()}` di RN.
                Button("Tambah") { addTodo() }
                    .disabled(
                        newTitle.trimmingCharacters(in: .whitespaces).isEmpty
                    )
            }
            .padding()

            // === FILTER / SEARCH ===
            // TextField sederhana untuk filter lokal (client-side).
            // ~ Analog: <TextInput> + filter state di RN.
            TextField("Filter...", text: $searchText)
                .textFieldStyle(.roundedBorder)
                .padding(.horizontal)

            // === LIST TODOS ===
            // List = FlatList di RN — virtualized, lazy rendering.
            List {
                // ForEach mengiterasi `filteredTodos` (computed property).
                // TodoItem conform Identifiable (dari @Model), jadi tidak perlu `id:`.
                ForEach(filteredTodos) { todo in
                    HStack {
                        // --- Tombol centang (toggle isDone) ---
                        // ButtonStyle default di List = tap area seluruh row.
                        // Kita wrap dalam Button agar hanya icon yang toggle.
                        Button {
                            toggle(todo)
                        } label: {
                            // SF Symbol: circle (belum) vs checkmark.circle.fill (done).
                            Image(
                                systemName: todo.isDone
                                    ? "checkmark.circle.fill" : "circle"
                            )
                            .foregroundStyle(todo.isDone ? .green : .gray)
                        }

                        // --- Judul task ---
                        // .strikethrough = coret teks kalau isDone.
                        // ~ Analog: textDecorationLine: 'line-through' di RN.
                        Text(todo.title)
                            .strikethrough(todo.isDone, color: .gray)
                            .foregroundStyle(todo.isDone ? .gray : .primary)
                    }
                }
                // .onDelete = swipe-to-delete gesture (built-in List).
                // Memberikan IndexSet (posisi item yang di-swipe).
                // ~ Analog: onDismiss di Swipeable / renderRightActions di RN.
                .onDelete(perform: deleteTodos)
            }
            .listStyle(.plain)
        }
        // .navigationTitle tetap berfungsi karena view ini berada di dalam
        // NavigationStack milik StorageDemoNavigation (parent).
        // TIDAK perlu NavigationStack sendiri.
        .navigationTitle("SwiftData Todo")
    }

    // ===================================================================
    // COMPUTED PROPERTY: filteredTodos
    // ~ Analog: useMemo(() => todos.filter(...), [todos, searchText])
    // SwiftUI otomatis re-compute saat `todos` atau `searchText` berubah.
    // ===================================================================
    private var filteredTodos: [TodoItem] {
        let query = searchText.trimmingCharacters(in: .whitespaces)
        if query.isEmpty { return todos }
        // localizedCaseInsensitiveContains = case-insensitive search.
        // ~ Analog: item.title.toLowerCase().includes(query.toLowerCase())
        return todos.filter { $0.title.localizedCaseInsensitiveContains(query) }
    }

    // ===================================================================
    // CREATE — Tambah todo baru ke database
    // ~ Analog: realm.write(() => { realm.create('TodoItem', { title }) })
    // ===================================================================
    private func addTodo() {
        let title = newTitle.trimmingCharacters(in: .whitespaces)
        // guard = early return kalau kondisi false.
        // ~ Analog: if (!title) return;
        guard !title.isEmpty else { return }

        // Buat instance TodoItem baru (lihat TodoItem.swift untuk init-nya).
        let newTodo = TodoItem(title: title)

        // modelContext.insert() = simpan ke database.
        // SwiftData AUTO-SAVE — tidak perlu panggil .save() manual.
        // @Query otomatis re-fetch → view re-render.
        modelContext.insert(newTodo)

        // Reset form input.
        newTitle = ""
    }

    // ===================================================================
    // UPDATE — Toggle status isDone
    // ~ Analog: realm.write(() => { todo.isDone = !todo.isDone })
    // Di SwiftData: cukup MUTASI properti langsung — auto-persist.
    // ===================================================================
    private func toggle(_ todo: TodoItem) {
        // .toggle() = ubah Bool (true→false, false→true).
        todo.isDone.toggle()
        // Perubahan otomatis disimpan oleh SwiftData.
        // @Query otomatis detect perubahan → view re-render.
    }

    // ===================================================================
    // DELETE — Hapus todo dari database
    // ~ Analog: realm.write(() => { realm.delete(todo) })
    // ===================================================================
    private func deleteTodos(at offsets: IndexSet) {
        // IndexSet = kumpulan index yang dipilih (dari swipe gesture).
        for index in offsets {
            // modelContext.delete() = hapus dari database.
            modelContext.delete(filteredTodos[index])
        }
        // Perubahan langsung dipersist + @Query re-render.
    }
}

#Preview {
    // Preview WAJIB punya modelContainer sendiri.
    // `inMemory: true` = database temporary (hilang saat preview ditutup).
    // Ini agar preview tidak merusak data production.
    // ~ Analog: setupTestDatabase() dengan in-memory SQLite.
    TodoListView()
        .modelContainer(for: TodoItem.self, inMemory: true)
}
