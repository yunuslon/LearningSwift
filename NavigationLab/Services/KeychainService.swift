//
//  KeychainService.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import Foundation
import Security

// ============================================================================
// KeychainService = wrapper untuk iOS Keychain — secure storage.
//
// ~ Analog React Native:
//   - expo-secure-store: SecureStore.setItemAsync(key, value)
//   - react-native-keychain: Keychain.setGenericPassword(user, pass)
//
// KENAPA KEYCHAIN, BUKAN UserDefaults?
//   - UserDefaults = plist file (bisa dibaca di device jailbreak)
//   - Keychain = encrypted storage (hardware-protected di device)
//   - Gunakan Keychain untuk: token, password, API key, refresh token
//   - Gunakan UserDefaults untuk: preferences, flags, non-sensitive data
//
// API Keychain asli (Security framework) sangat VERBOSE dan C-style.
// Kita buat wrapper Swift yang clean — pattern umum di production app.
//
// Keychain menyimpan data sebagai `Data` (binary).
// Kita convert String ↔ Data secara internal.
// ============================================================================
enum KeychainService {

    // =========================================================================
    // MARK: - Save (simpan string ke Keychain)
    //
    // ~ Analog:
    //   await SecureStore.setItemAsync('authToken', tokenValue)
    //   await Keychain.setGenericPassword('user', token)
    //
    // Parameter:
    //   - value: String yang akan disimpan (token, password)
    //   - key: identifier unik (seperti key di AsyncStorage)
    //
    // Return: Bool (berhasil/gagal) — bisa diabaikan dengan @discardableResult.
    // =========================================================================
    @discardableResult
    static func save(_ value: String, forKey key: String) -> Bool {
        // Convert String → Data (binary).
        // Keychain API hanya menerima Data, bukan String langsung.
        guard let data = value.data(using: .utf8) else { return false }

        // Hapus value lama dulu (Keychain tidak support "update" langsung).
        // Kalau key sudah ada dan kita add lagi → error duplicate.
        // Jadi: delete dulu, baru add. Pattern standar Keychain.
        delete(forKey: key)

        // Query dictionary — konfigurasi item yang akan disimpan.
        // Ini API C-style Apple yang dibungkus jadi Swift dictionary.
        // Setiap key (kSecClass, kSecAttrAccount, dll) adalah CFString constant.
        let query: [String: Any] = [
            // kSecClass: tipe item. genericPassword = key-value pair.
            // ~ Analog: "tipe storage" — kita pakai generic password storage.
            kSecClass as String: kSecClassGenericPassword,

            // kSecAttrAccount: identifier/key untuk item ini.
            // ~ Analog: key di SecureStore.setItemAsync(KEY, value)
            kSecAttrAccount as String: key,

            // kSecValueData: data yang disimpan (binary).
            kSecValueData as String: data
        ]

        // SecItemAdd = simpan item ke Keychain.
        // Return OSStatus — errSecSuccess (0) kalau berhasil.
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }

    // =========================================================================
    // MARK: - Load (baca string dari Keychain)
    //
    // ~ Analog:
    //   const token = await SecureStore.getItemAsync('authToken')
    //   const creds = await Keychain.getGenericPassword()
    //
    // Return: String? (nil kalau key tidak ditemukan).
    // =========================================================================
    static func load(forKey key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            // kSecReturnData: minta Keychain kembalikan data (bukan hanya status).
            kSecReturnData as String: true,
            // kSecMatchLimit: hanya ambil 1 result (bukan semua yang cocok).
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        // SecItemCopyMatching = baca item dari Keychain.
        // `result` = reference ke data yang dikembalikan (AnyObject?).
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        // Kalau gagal (key tidak ada, atau error lain), return nil.
        guard status == errSecSuccess,
              let data = result as? Data,
              let string = String(data: data, encoding: .utf8) else {
            return nil
        }

        return string
    }

    // =========================================================================
    // MARK: - Delete (hapus item dari Keychain)
    //
    // ~ Analog:
    //   await SecureStore.deleteItemAsync('authToken')
    //   await Keychain.resetGenericPassword()
    //
    // Dipanggil saat logout atau token expired.
    // =========================================================================
    @discardableResult
    static func delete(forKey key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key
        ]

        // SecItemDelete = hapus item yang cocok dengan query.
        let status = SecItemDelete(query as CFDictionary)
        // errSecSuccess = berhasil hapus.
        // errSecItemNotFound = key memang tidak ada (juga "OK" — idempotent).
        return status == errSecSuccess || status == errSecItemNotFound
    }

    // =========================================================================
    // MARK: - Exists (cek apakah key ada)
    //
    // Berguna untuk cek "sudah login?" tanpa perlu load full token.
    // =========================================================================
    static func exists(forKey key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            // kSecReturnData false = hanya cek ada/tidak, jangan load data.
            kSecReturnData as String: false
        ]

        let status = SecItemCopyMatching(query as CFDictionary, nil)
        return status == errSecSuccess
    }
}
