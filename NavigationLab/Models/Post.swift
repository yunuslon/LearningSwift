//
//  Post.swift
//  NavigationLab
//
//  Created by M Yunus on 09/08/26.
//

import Foundation

// ============================================================================
// Post = model data dari API JSONPlaceholder (/posts endpoint).
//
// Protocol yang dipakai:
//   - `Codable`      = bisa decode dari JSON response API secara otomatis
//   - `Identifiable` = punya `id` → bisa dipakai di ForEach/List tanpa `id:`
//   - `Hashable`     = WAJIB untuk NavigationLink(value:) & navigationDestination
//
// ~ Analog TypeScript:
//   interface Post {
//     id: number;
//     userId: number;
//     title: string;
//     body: string;
//   }
//
// JSON dari API:
//   { "id": 1, "userId": 1, "title": "...", "body": "..." }
//
// Kenapa `let` bukan `var`?
//   Data dari API biasanya immutable — tidak perlu diubah setelah decode.
//   `let` = const di TypeScript.
//
// Kenapa butuh `Hashable` (bukan hanya Identifiable)?
//   NavigationLink(value: post) mengharuskan nilai `post` bisa di-hash,
//   supaya SwiftUI bisa mencocokkan value di navigation path ke screen.
//   Beda dengan Identifiable (untuk list) — Hashable untuk navigation.
//   Struct yang semua property-nya Hashable (Int, String) otomatis
//   mendapatkan konformansi Hashable tanpa kode tambahan.
// ============================================================================
struct Post: Codable, Identifiable, Hashable {
    let id: Int
    let userId: Int
    let title: String
    let body: String
}
