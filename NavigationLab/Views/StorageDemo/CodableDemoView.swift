//
//  CodableDemoView.swift
//  NavigationLab
//
//  Created by M Yunus on 07/08/26.
//

import SwiftUI

// ============================================================================
// Demo Codable — simpan STRUKTUR data (struct/class) ke disk via UserDefaults.
//
// @AppStorage hanya bisa simpan tipe primitif (String, Int, Bool, dll).
// Kalau mau simpan OBJECT kompleks (struct dengan array, nested object),
// harus ENCODE dulu ke Data (binary) → baru simpan.
//
// Alur:
//   1. Struct conform `Codable`
//   2. Encode: struct → Data (binary JSON) via JSONEncoder
//   3. Simpan: UserDefaults.set(data, forKey: key)
//   4. Load:   UserDefaults.data(forKey: key) → Data
//   5. Decode: Data → struct via JSONDecoder
//
// ~ ANALOG React Native:
//   Simpan: const json = JSON.stringify(profile);
//           await AsyncStorage.setItem('profile', json);
//   Load:   const json = await AsyncStorage.getItem('profile');
//           const profile = JSON.parse(json);
//
// BEDANYA: Swift punya TYPE SAFETY — decode langsung jadi struct,
//          bukan `any` object seperti di JavaScript.
// ============================================================================
struct CodableDemoView: View {

    // --- State lokal (belum tersimpan, hanya di memory) ---
    // Ini akan di-encode & disimpan saat user tekan "Simpan ke Storage".
    // ~ Analog: const [name, setName] = useState("")
    @State private var name: String = ""
    // ~ Analog: const [age, setAge] = useState(0)
    @State private var age: Int = 0
    // Input field untuk hobi baru (sebelum ditambahkan ke array).
    @State private var hobbyInput: String = ""
    // Array hobi yang akan disimpan sebagai bagian dari UserProfile.
    // ~ Analog: const [hobbies, setHobbies] = useState<string[]>([])
    @State private var hobbies: [String] = []

    // Pesan feedback untuk user setelah save/load.
    @State private var statusMessage: String = ""

    // Key string untuk menyimpan di UserDefaults.
    // ~ Analog: const STORAGE_KEY = 'savedProfile'
    private let storageKey = "savedProfile"

    var body: some View {
        Form {

            // === SECTION 1: Input data ===
            Section("Form Data") {
                // TextField untuk nama.
                TextField("Nama", text: $name)
                // Stepper = angka naik/turun (+ / −).
                // `in: 0...100` = range yang diperbolehkan.
                // ~ Analog: <Slider value={age} min={0} max={100} />
                Stepper("Umur: \(age)", value: $age, in: 0...100)
            }

            // === SECTION 2: Array input ===
            Section("Hobi") {
                // Input satu hobi + tombol tambah ke array.
                HStack {
                    TextField("Hobi baru", text: $hobbyInput)
                    Button("+") {
                        // Trim whitespace sebelum tambah.
                        let trimmed = hobbyInput.trimmingCharacters(in: .whitespaces)
                        if !trimmed.isEmpty {
                            // .append() = push ke array.
                            // ~ Analog: setHobbies([...hobbies, trimmed])
                            hobbies.append(trimmed)
                            hobbyInput = ""
                        }
                    }
                }
                // Tampilkan daftar hobi (di memory, belum disimpan).
                // .joined(separator:) = array.join(", ") di JavaScript.
                if !hobbies.isEmpty {
                    Text("Hobi: \(hobbies.joined(separator: ", "))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            // === SECTION 3: Simpan & Muat ===
            Section("Aksi") {
                // Tombol SIMPAN: encode struct → Data → UserDefaults.
                Button("Simpan ke Storage") { saveProfile() }

                // Tombol MUAT: UserDefaults → Data → decode → struct → isi form.
                Button("Muat dari Storage") { loadProfile() }

                // Feedback status.
                if !statusMessage.isEmpty {
                    Text(statusMessage)
                        .font(.caption)
                        .foregroundStyle(.blue)
                }
            }

            // === SECTION 4: Penjelasan Alur ===
            Section("Bagaimana ini bekerja") {
                Text("1. Buat struct UserProfile (Codable)")
                Text("2. JSONEncoder → encode struct jadi Data")
                Text("3. UserDefaults.set(data, forKey:) → simpan")
                Text("4. UserDefaults.data(forKey:) → ambil Data")
                Text("5. JSONDecoder → decode Data jadi struct")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .navigationTitle("Codable (JSON)")
        // .onAppear = dipanggil sekali saat view pertama muncul.
        // ~ Analog: useEffect(() => { loadFromStorage() }, [])
        .onAppear(perform: loadProfileIfExists)
    }

    // ===================================================================
    // SIMPAN — encode struct UserProfile menjadi JSON Data, lalu simpan.
    // ~ Analog:
    //   const profile = { name, age, hobbies };
    //   const json = JSON.stringify(profile);
    //   await AsyncStorage.setItem('savedProfile', json);
    // ===================================================================
    private func saveProfile() {
        // Buat instance struct dari state saat ini.
        let profile = UserProfile(name: name, age: age, hobbies: hobbies)
        // Panggil helper StorageService (lihat Services/StorageService.swift).
        StorageService.save(profile, forKey: storageKey)
        statusMessage = "Tersimpan! (name: \(profile.name), hobbies: \(profile.hobbies.count))"
    }

    // ===================================================================
    // MUAT — ambil Data dari UserDefaults, decode jadi struct UserProfile.
    // ~ Analog:
    //   const json = await AsyncStorage.getItem('savedProfile');
    //   const profile = json ? JSON.parse(json) : null;
    // ===================================================================
    private func loadProfile() {
        // StorageService.load() return Optional (T?) — nil kalau tidak ada.
        // `if let` = unwrap optional. Kalau nil, masuk else.
        // ~ Analog: if (profile !== null) { ... } else { ... }
        if let saved = StorageService.load(UserProfile.self, forKey: storageKey) {
            name = saved.name
            age = saved.age
            hobbies = saved.hobbies
            statusMessage = "Dimuat dari storage."
        } else {
            statusMessage = "Belum ada data tersimpan."
        }
    }

    // Load otomatis saat view muncul (isi form dari data lama kalau ada).
    private func loadProfileIfExists() {
        if let saved = StorageService.load(UserProfile.self, forKey: storageKey) {
            name = saved.name
            age = saved.age
            hobbies = saved.hobbies
        }
    }
}

#Preview {
    NavigationStack {
        CodableDemoView()
    }
}
