//
//  User.swift
//  NavigationLab
//
//  Created by M Yunus on 09/08/26.
//

import Foundation

// ============================================================================
// User = model data dari API JSONPlaceholder (/users endpoint).
//
// Protocol yang dipakai:
//   - `Codable`      = bisa decode dari JSON response API secara otomatis
//   - `Identifiable` = punya `id` → bisa dipakai di ForEach/List tanpa `id:`
//
// Catatan: User TIDAK conform `Hashable` karena tidak dipakai di
// NavigationLink(value:) — hanya ditampilkan dalam List biasa.
// Tambahkan Hashable kalau nanti user dipakai untuk navigasi.
//
// ~ Analog TypeScript:
//   interface User {
//     id: number;
//     name: string;
//     email: string;
//     phone: string;
//   }
//
// JSON dari API:
//   { "id": 1, "name": "Leanne Graham", "email": "...", "phone": "..." }
//
// CATATAN PENTING: JSONPlaceholder /users punya lebih banyak field
// (address, company, website, dll). Codable TIDAK perlu semua field —
// cukup property yang mau dipakai. Field yang tidak ada di struct
// = diabaikan saat decode (aman, tidak crash).
// ~ Analog: Pick<FullUser, 'id' | 'name' | 'email' | 'phone'> di TS.
// ============================================================================
struct User: Codable, Identifiable {
    let id: Int
    let name: String
    let email: String
    let phone: String
}
