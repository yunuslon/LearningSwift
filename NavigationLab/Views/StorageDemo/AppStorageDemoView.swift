//
//  AppStorageDemoView.swift
//  NavigationLab
//
//  Created by M Yunus on 07/08/26.
//

import SwiftUI

// ============================================================================
// Demo @AppStorage — property wrapper untuk key-value storage yang AUTO-SYNC
// ke UserDefaults. Data tetap tersimpan saat app ditutup & dibuka lagi.
//
// UserDefaults = plist file di disk yang menyimpan pasangan key-value.
// @AppStorage = wrapper SwiftUI yang bikin UserDefaults terasa seperti @State.
//
// ~ ANALOG React Native (AsyncStorage):
//   GET:  const name = await AsyncStorage.getItem('username')
//   SET:  await AsyncStorage.setItem('username', 'Yunus')
//   DEL:  await AsyncStorage.removeItem('username')
//
// BEDANYA: di SwiftUI tidak perlu `await` (sinkron) dan otomatis trigger
// re-render saat berubah — persis seperti @State tapi tersimpan di disk.
//
// KAPAN PAKAI:
//   - Preferences (theme, bahasa, font size)
//   - Flag (onboarding, first launch, logged in)
//   - Data kecil primitif (String, Int, Bool, Double, URL, Data)
// JANGAN PAKAI untuk:
//   - Data besar (array ratusan objek) → pakai SwiftData
//   - Data sensitif (token, password) → pakai Keychain
// ============================================================================
struct AppStorageDemoView: View {

    // @AppStorage("key") = declare property yang bound ke UserDefaults.
    // "username" = key string di UserDefaults (seperti key di AsyncStorage).
    // `= ""` = default value HANYA dipakai kalau key belum pernah disimpan.
    // Setelah pernah disimpan, nilai dari disk yang dipakai.
    // ~ Analog: const [username, setUsername] = useState(
    //            await AsyncStorage.getItem('username') || "" )
    @AppStorage("username") private var username: String = ""

    // Bool — cocok untuk toggle/switch preferences.
    // ~ Analog: const [darkMode, setDarkMode] = useState(
    //            JSON.parse(await AsyncStorage.getItem('darkMode')) || false )
    @AppStorage("darkMode") private var isDarkMode: Bool = false

    // Flag onboarding — setelah user selesai, set true → tidak tampil lagi.
    // ~ Analog: const [hasOnboarded, setHasOnboarded] = useState(
    //            JSON.parse(await AsyncStorage.getItem('hasCompletedOnboarding')) || false )
    @AppStorage("hasCompletedOnboarding") private var hasOnboarded: Bool = false

    var body: some View {
        Form {

            // === SECTION 1: String storage ===
            Section("Teks — @AppStorage String") {
                // $username = binding dua arah.
                // Setiap karakter diketik → otomatis disimpan ke UserDefaults.
                // ~ Analog: onChangeText={(v) => { setUsername(v); AsyncStorage.setItem('username', v) }}
                // Tapi di SwiftUI: TIDAK perlu manual — @AppStorage handle semuanya.
                TextField("Nama pengguna", text: $username)

                // Conditional rendering: tampilkan greeting kalau ada isinya.
                // ~ Analog: {username && <Text>Halo, {username}!</Text>}
                if !username.isEmpty {
                    Text("Halo, \(username)!")
                }

                Text("Tutup app & buka lagi — nama tetap ada.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            // === SECTION 2: Bool storage ===
            Section("Toggle — @AppStorage Bool") {
                // Toggle (Switch di RN) dengan binding ke @AppStorage Bool.
                // $isDarkMode = setiap toggle → simpan ke disk otomatis.
                Toggle("Mode Gelap", isOn: $isDarkMode)

                // Tampilkan status terkini.
                Text(isDarkMode ? "Dark aktif" : "Dark nonaktif")
                    .foregroundStyle(isDarkMode ? .green : .gray)

                Text("Di RN: <Switch value={darkMode} onValueChange={v => { setDarkMode(v); AsyncStorage.setItem('darkMode', v) }} />")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            // === SECTION 3: Flag storage ===
            Section("Flag — @AppStorage Bool") {
                // Use case nyata: cek first-launch / onboarding completed.
                Toggle("Sudah onboarding", isOn: $hasOnboarded)

                Text("Pakai untuk skip onboarding screen di app berikutnya.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            // === SECTION 4: Reset semua ===
            Section("Reset") {
                Button("Hapus Semua Keys") {
                    // removeObject = hapus key dari UserDefaults.
                    // ~ Analog: await AsyncStorage.removeItem('username')
                    UserDefaults.standard.removeObject(forKey: "username")
                    UserDefaults.standard.removeObject(forKey: "darkMode")
                    UserDefaults.standard.removeObject(forKey: "hasCompletedOnboarding")

                    // PENTING: removeObject menghapus dari disk, tapi @AppStorage
                    // di memory belum otomatis ke-reset. Kita harus assign ulang
                    // secara eksplisit agar view langsung update.
                    username = ""
                    isDarkMode = false
                    hasOnboarded = false
                }
                .foregroundStyle(.red)

                Text("removeObject + reset manual agar view update.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("@AppStorage")
    }
}

#Preview {
    NavigationStack {
        AppStorageDemoView()
    }
}
