//
//  TodoItem.swift
//  NavigationLab
//
//  Created by M Yunus on 07/08/26.
//

import Foundation
import SwiftData

// ============================================================================
// @Model = macro SwiftData untuk membuat ENTITY database (seperti tabel SQL).
//
// ~ Analog React Native:
//   Realm:          class TodoItem extends Realm.Object { ... }
//   WatermelonDB:   class TodoItem extends Model { ... }
//   SQLite:         CREATE TABLE todos (title TEXT, isDone INTEGER, ...)
//
// Kenapa pakai CLASS (bukan struct)?
//   - SwiftData butuh reference type (class) karena ia TRACK perubahan
//     pada object yang SAMA (identity-based, bukan value-based).
//   - Struct di-copy setiap assignment → SwiftData tidak bisa track.
//   - @Model otomatis menambahkan: Identifiable, Hashable, Observable.
//
// Apa yang @Model lakukan di balik layar:
//   1. Generate schema database dari properties
//   2. Auto-persist perubahan properti ke disk
//   3. Trigger @Query re-render saat data berubah
//   4. Handle relationships antar entity (kalau ada)
//
// ATURAN:
//   - HARUS class (bukan struct)
//   - HARUS punya init()
//   - Properties = kolom di tabel database
//   - Perubahan properti otomatis disimpan (auto-save)
// ============================================================================
@Model
class TodoItem {

    // === KOLOM DATABASE ===

    // Judul task — tipe String, wajib diisi.
    // ~ Analog: @column('title') title!: string; (TypeORM style)
    var title: String

    // Status selesai/belum — default false.
    // ~ Analog: @column('is_done') isDone: boolean = false;
    var isDone: Bool

    // Tanggal dibuat — untuk sorting (terbaru/terlama).
    // `Date` di Swift = Date() timestamp.
    // ~ Analog: @column('created_at') createdAt: Date = new Date();
    var createdAt: Date

    // === INIT (Constructor) ===
    // Wajib ada untuk @Model — SwiftData memanggilnya saat create entity baru.
    // `isDone: Bool = false` = parameter dengan default value.
    // ~ Analog: constructor(title: string, isDone = false) { ... }
    init(title: String, isDone: Bool = false) {
        self.title = title          // `self.` = this. di JavaScript
        self.isDone = isDone
        self.createdAt = Date()     // Date() = timestamp saat ini (Date.now())
    }

    // CATATAN: @Model otomatis menambahkan `id` (PersistentIdentifier)
    // sehingga TodoItem otomatis conform Identifiable.
    // Tidak perlu declare `let id = UUID()` manual.
}
