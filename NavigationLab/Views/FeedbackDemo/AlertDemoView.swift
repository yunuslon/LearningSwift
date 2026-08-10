//
//  AlertDemoView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo Alert & confirmationDialog — dialog feedback bawaan iOS.
//
// ~ Analog React Native:
//   - Alert.alert("Title", "Message", [buttons])
//   - ActionSheet (deprecated) / BottomSheet
//
// Di SwiftUI ada 2 jenis dialog:
//   1. `.alert()` — popup tengah layar (analog Alert.alert di RN)
//   2. `.confirmationDialog()` — sheet dari bawah (analog ActionSheet di RN)
//
// Keduanya dipicu oleh @State Bool (isPresented) atau Optional (item).
// ============================================================================
struct AlertDemoView: View {

    // --- State untuk trigger dialog ---

    // Alert sederhana (OK saja)
    // ~ Analog: const [showSimple, setShowSimple] = useState(false)
    @State private var showSimpleAlert = false

    // Alert dengan aksi (Hapus/Batal)
    @State private var showDestructiveAlert = false

    // Alert dengan TextField (input)
    @State private var showInputAlert = false
    @State private var inputText = ""

    // confirmationDialog (ActionSheet style)
    @State private var showActionSheet = false

    // confirmationDialog dipicu oleh item (data-driven)
    @State private var selectedItem: String? = nil

    // Feedback text untuk demo
    @State private var feedbackMessage = ""

    var body: some View {
        Form {

            // ============================================================
            // SECTION 1: Alert Sederhana — hanya info + OK
            // ~ Analog: Alert.alert("Title", "Message", [{ text: "OK" }])
            // ============================================================
            Section("Alert Sederhana") {
                Button("Tampilkan Alert Info") {
                    // Set state true → alert muncul.
                    // ~ Analog: setShowSimple(true)
                    showSimpleAlert = true
                }
            }

            // ============================================================
            // SECTION 2: Alert Destructive — konfirmasi hapus
            // ~ Analog: Alert.alert("Hapus?", "...", [
            //   { text: "Batal", style: "cancel" },
            //   { text: "Hapus", style: "destructive", onPress: () => delete() }
            // ])
            // ============================================================
            Section("Alert Destructive") {
                Button("Hapus Data") {
                    showDestructiveAlert = true
                }
                .foregroundStyle(.red)
            }

            // ============================================================
            // SECTION 3: Alert dengan TextField
            // ~ Analog: prompt() / Alert.prompt di iOS RN
            // iOS 16+ mendukung TextField di dalam Alert.
            // ============================================================
            Section("Alert dengan Input") {
                Button("Rename Item") {
                    showInputAlert = true
                }
                if !inputText.isEmpty {
                    Text("Input: \(inputText)")
                        .foregroundStyle(.blue)
                }
            }

            // ============================================================
            // SECTION 4: confirmationDialog — ActionSheet dari bawah
            // ~ Analog: ActionSheet di RN (deprecated) atau custom BottomSheet
            //
            // Gunakan kalau ada BANYAK opsi (> 2).
            // Alert cocok untuk 1-2 aksi; confirmationDialog untuk 3+ opsi.
            // ============================================================
            Section("confirmationDialog (ActionSheet)") {
                Button("Pilih Aksi") {
                    showActionSheet = true
                }
            }

            // ============================================================
            // SECTION 5: confirmationDialog dipicu oleh item (Optional)
            // ~ Analog: ActionSheet yang muncul berdasarkan data tertentu.
            // Pola ini lebih aman: dialog muncul HANYA kalau item != nil.
            // ============================================================
            Section("confirmationDialog (item-based)") {
                ForEach(["File A", "File B", "File C"], id: \.self) { file in
                    Button(file) {
                        selectedItem = file
                    }
                }
            }

            // --- Feedback ---
            if !feedbackMessage.isEmpty {
                Section("Hasil") {
                    Text(feedbackMessage)
                        .foregroundStyle(.green)
                }
            }
        }
        .navigationTitle("Alert & Dialog")
        .navigationBarTitleDisplayMode(.inline)

        // ==================================================================
        // MARK: - Alert Modifiers
        // Semua .alert() dan .confirmationDialog() di-attach ke view.
        // Bisa di-chain (multiple alert di satu view — masing-masing trigger berbeda).
        // ==================================================================

        // --- Alert 1: Sederhana ---
        // .alert("Title", isPresented: $bool) { buttons } message: { Text }
        // `isPresented` otomatis di-set false saat dialog dismiss.
        .alert("Informasi", isPresented: $showSimpleAlert) {
            // Tombol default "OK" — kalau tidak ditambahkan, SwiftUI auto-tambahkan OK.
            Button("OK", role: .cancel) { }
        } message: {
            // Pesan di bawah title.
            Text("Ini adalah alert informasi sederhana.")
        }

        // --- Alert 2: Destructive ---
        .alert("Hapus Data?", isPresented: $showDestructiveAlert) {
            // Tombol Batal — role: .cancel = style abu-abu, selalu muncul terakhir.
            Button("Batal", role: .cancel) { }
            // Tombol Hapus — role: .destructive = merah.
            Button("Hapus", role: .destructive) {
                feedbackMessage = "Data dihapus!"
            }
        } message: {
            Text("Aksi ini tidak bisa dibatalkan. Yakin ingin menghapus?")
        }

        // --- Alert 3: Dengan TextField ---
        .alert("Rename", isPresented: $showInputAlert) {
            // TextField DI DALAM alert — iOS 16+.
            // ~ Analog: Alert.prompt di iOS.
            TextField("Nama baru", text: $inputText)
            Button("Simpan") {
                feedbackMessage = "Renamed to: \(inputText)"
            }
            Button("Batal", role: .cancel) { }
        } message: {
            Text("Masukkan nama baru untuk item ini.")
        }

        // --- confirmationDialog (ActionSheet style) ---
        // .confirmationDialog("Title", isPresented: $bool) { buttons }
        // Muncul dari BAWAH layar (bukan popup tengah seperti alert).
        // ~ Analog: ActionSheet.show(options) di RN
        .confirmationDialog("Pilih Aksi", isPresented: $showActionSheet) {
            Button("Share") { feedbackMessage = "Shared!" }
            Button("Copy Link") { feedbackMessage = "Link copied!" }
            Button("Report") { feedbackMessage = "Reported!" }
            // role: .cancel = tombol "Batal" di paling bawah (auto-style)
            Button("Batal", role: .cancel) { }
        } message: {
            Text("Apa yang ingin kamu lakukan?")
        }

        // --- confirmationDialog dipicu oleh item ---
        // .confirmationDialog("Title", isPresented: Binding, presenting: data)
        // `presenting:` = data yang dikirim ke dialog (seperti route.params).
        .confirmationDialog(
            "Aksi untuk file",
            isPresented: Binding(
                get: { selectedItem != nil },
                set: { if !$0 { selectedItem = nil } }
            ),
            presenting: selectedItem
        ) { item in
            Button("Rename \(item)") { feedbackMessage = "Renamed: \(item)" }
            Button("Delete \(item)", role: .destructive) { feedbackMessage = "Deleted: \(item)" }
            Button("Batal", role: .cancel) { }
        } message: { item in
            Text("File: \(item)")
        }
    }
}

#Preview {
    NavigationStack {
        AlertDemoView()
    }
}
