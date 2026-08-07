//
//  StorageService.swift
//  NavigationLab
//
//  Created by M Yunus on 07/08/26.
//

import Foundation

// ============================================================================
// StorageService = helper GENERIC untuk simpan/load object Codable ke UserDefaults.
//
// Kenapa `enum` bukan `class`/`struct`?
//   - enum tanpa case = TIDAK bisa di-instantiate (singleton pattern).
//   - Semua method `static` → panggil langsung: StorageService.save(...)
//   - ~ Analog: export const StorageService = { save(), load() } (module pattern JS)
//
// ~ Analog React Native:
//   // utils/storage.ts
//   export const save = async (key, obj) => {
//     await AsyncStorage.setItem(key, JSON.stringify(obj))
//   }
//   export const load = async (key) => {
//     const s = await AsyncStorage.getItem(key)
//     return s ? JSON.parse(s) : null
//   }
//
// BEDANYA:
//   - Swift: SINKRON (tidak perlu await) karena UserDefaults di main thread
//   - Swift: TYPE-SAFE — decode langsung jadi struct yang benar
//   - Swift: `do/catch` wajib karena encode/decode bisa throw error
// ============================================================================
enum StorageService {

    // =========================================================================
    // MARK: - SAVE (Encode + Write ke UserDefaults)
    //
    // `<T: Codable>` = GENERIC — method ini bisa dipakai untuk TIPE APAPUN
    // yang conform Codable (UserProfile, [String], dll).
    // ~ Analog TypeScript: function save<T>(value: T, key: string): void
    //
    // Parameter:
    //   - value: object yang akan disimpan (harus Codable)
    //   - key: string identifier di UserDefaults
    //
    // ~ Analog:
    //   const save = async <T>(value: T, key: string) => {
    //     const json = JSON.stringify(value);
    //     await AsyncStorage.setItem(key, json);
    //   }
    // =========================================================================
    static func save<T: Codable>(_ value: T, forKey key: String) {

        // JSONEncoder = object yang mengubah Codable → Data (binary JSON).
        // ~ Analog: JSON.stringify()
        let encoder = JSONEncoder()

        // `do/catch` = try-catch di JavaScript.
        // Wajib karena encode() bisa gagal (throw error).
        do {
            // `try` = keyword wajib sebelum function yang bisa throw.
            // ~ Analog: const data = await riskyOperation()
            let data = try encoder.encode(value)

            // UserDefaults.standard = singleton akses ke plist storage.
            // .set(data, forKey:) = simpan Data ke disk dengan key tertentu.
            // ~ Analog: AsyncStorage.setItem(key, data)
            UserDefaults.standard.set(data, forKey: key)

        } catch {
            // `error` = variable otomatis di catch block (seperti `e` di catch(e)).
            // Di production: log error, jangan crash.
            print("StorageService.save gagal encode \(T.self): \(error)")
        }
    }

    // =========================================================================
    // MARK: - LOAD (Read dari UserDefaults + Decode)
    //
    // Return type: `T?` (Optional) — bisa nil kalau:
    //   1. Key belum pernah disimpan
    //   2. Data corrupt / tidak bisa di-decode
    //
    // Parameter:
    //   - type: tipe yang diharapkan (e.g. UserProfile.self)
    //   - key: string identifier di UserDefaults
    //
    // ~ Analog:
    //   const load = async <T>(key: string): T | null => {
    //     const json = await AsyncStorage.getItem(key);
    //     return json ? JSON.parse(json) as T : null;
    //   }
    // =========================================================================
    static func load<T: Codable>(_ type: T.Type, forKey key: String) -> T? {

        // `guard let` = early return kalau nil.
        // UserDefaults.data(forKey:) return Data? (optional).
        // Kalau key tidak ada → return nil langsung.
        // ~ Analog: const data = await AsyncStorage.getItem(key); if (!data) return null;
        guard let data = UserDefaults.standard.data(forKey: key) else {
            return nil
        }

        // JSONDecoder = object yang mengubah Data (binary JSON) → Codable struct.
        // ~ Analog: JSON.parse(data)
        let decoder = JSONDecoder()

        do {
            // decode(type, from: data) = parse Data menjadi tipe `T`.
            // `type` di sini adalah Type metatype (e.g. UserProfile.self).
            // ~ Analog: JSON.parse(data) as UserProfile
            return try decoder.decode(type, from: data)
        } catch {
            // Gagal decode: data corrupt, atau skema struct berubah.
            // Return nil agar caller bisa handle (tampilkan "belum ada data").
            print("StorageService.load gagal decode \(T.self): \(error)")
            return nil
        }
    }
}
