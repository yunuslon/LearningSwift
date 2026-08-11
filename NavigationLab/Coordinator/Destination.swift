//
//  Destination.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import Foundation

// ============================================================================
// Destination = enum SEMUA route/screen yang bisa dinavigasi di app.
//
// ~ Analog React Navigation:
//   // navigation/types.ts
//   type RootStackParamList = {
//     Home: undefined
//     PostList: undefined
//     PostDetail: { post: Post }
//     UserList: undefined
//     Settings: undefined
//     Login: undefined
//   }
//
// KENAPA CENTRALIZED ENUM?
//
// 1. TYPE-SAFE: compiler memaksa handle semua case — tidak bisa typo route name
// 2. SINGLE SOURCE OF TRUTH: semua route terdaftar di 1 tempat
// 3. PARAMETER JELAS: setiap route tahu persis data apa yang dibutuhkan
// 4. DEEP LINK READY: bisa parse URL → Destination → navigate
//
// Sebelumnya kita pakai String ("posts", "users") di navigationDestination —
// itu tidak type-safe dan bisa typo tanpa error.
//
// Hashable wajib karena dipakai di NavigationPath / navigationDestination.
// ============================================================================
enum Destination: Hashable {

    // --- Posts feature ---
    case postList                   // list semua posts
    case postDetail(Post)           // detail 1 post (bawa data Post)

    // --- Users feature ---
    case userList                   // list semua users

    // --- Auth ---
    case login                      // login screen
    case protected                  // protected content setelah login

    // --- Demo screens (existing tabs) ---
    case keychainDemo               // keychain API demo
}
