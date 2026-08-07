//
//  UserProfile.swift
//  NavigationLab
//
//  Created by M Yunus on 07/08/26.
//

import Foundation

// ============================================================================
// UserProfile = struct yang conform ke protocol `Codable`.
//
// `Codable` = gabungan 2 protocol:
//   - `Encodable`: bisa diubah menjadi Data (binary JSON) → untuk SIMPAN
//   - `Decodable`: bisa dibuat dari Data (binary JSON) → untuk LOAD
//
// Cukup tulis `: Codable` dan Swift compiler otomatis generate
// kode encode/decode untuk SEMUA properties (tanpa manual mapping).
//
// ~ Analog TypeScript:
//   interface UserProfile {
//     name: string;
//     age: number;
//     hobbies: string[];
//   }
//   // + JSON.stringify(profile) untuk simpan
//   // + JSON.parse(json) as UserProfile untuk load
//
// BEDANYA: di Swift, decode GAGAL kalau tipe tidak cocok (type-safe).
//          Di JS, JSON.parse bisa return apa saja tanpa validasi.
//
// KAPAN PAKAI Codable:
//   - Simpan struct/object ke UserDefaults (via JSONEncoder)
//   - Decode response API (networking, nanti dipelajari)
//   - Simpan ke file di disk
//   - Komunikasi antar app (via JSON)
// ============================================================================
struct UserProfile: Codable {

    // Semua property yang bertipe standar (String, Int, Bool, Array, dll)
    // OTOMATIS di-encode/decode tanpa kode tambahan.
    var name: String        // → JSON: "name": "Yunus"
    var age: Int            // → JSON: "age": 25
    var hobbies: [String]   // → JSON: "hobbies": ["coding", "gaming"]

    // Hasil encode (JSON string):
    // {"name":"Yunus","age":25,"hobbies":["coding","gaming"]}

    // =========================================================================
    // CodingKeys (OPSIONAL) — dipakai kalau nama property Swift
    // BEDA dengan key di JSON (misal dari API).
    //
    // Contoh: kalau JSON response punya key "full_name" tapi property kita `name`:
    //   enum CodingKeys: String, CodingKey {
    //       case name = "full_name"   // mapping: JSON "full_name" → Swift `name`
    //       case age
    //       case hobbies
    //   }
    //
    // Kalau semua nama SAMA (seperti di sini), TIDAK perlu CodingKeys.
    // =========================================================================
}
