//
//  NavigationLabApp.swift
//  NavigationLab
//
//  Created by M Yunus on 04/08/26.
//

import SwiftUI
import SwiftData      // Framework database lokal Apple (iOS 17+)

// ============================================================================
// @main = menandakan file ini adalah ENTRY POINT aplikasi.
// ~ Analog: index.js + AppRegistry.registerComponent('App', () => App) di RN.
// Swift mengeksekusi struct ini paling pertama saat app dijalankan.
//
// Struct `App` (bukan View) — mendefinisikan SCENE (window/lifecycle),
// bukan UI component. Hanya ada 1 @main per aplikasi.
// ============================================================================
@main
struct NavigationLabApp: App {

    // `body: some Scene` = mendefinisikan scene (unit UI window).
    // ~ Analog: function App() { return <NavigationContainer>...</NavigationContainer> }
    var body: some Scene {

        // WindowGroup = container utama aplikasi iOS.
        // Membungkus ROOT VIEW yang ditampilkan di layar.
        // ~ Analog: <AppRegistry> yang render App component.
        WindowGroup {
            ContentView()
        }
        // ==================================================================
        // .modelContainer(for:) = SETUP DATABASE SwiftData di level app.
        //
        // Apa yang dilakukan:
        //   1. Membuat/membuka file database SQLite di disk
        //   2. Generate schema dari class @Model (TodoItem)
        //   3. Inject `modelContext` ke semua view di bawahnya via Environment
        //
        // ~ Analog React Native:
        //   Realm:        Realm.open({ schema: [TodoItemSchema] })
        //   WatermelonDB: database.adapter.initialize()
        //   SQLite:       SQLite.openDatabase('app.db')
        //
        // ATURAN:
        //   - WAJIB ada di level App/Scene (paling atas)
        //   - Kalau lupa → view yang pakai @Query/@Environment(\.modelContext) CRASH
        //   - Bisa multiple entity: .modelContainer(for: [TodoItem.self, Note.self])
        // ==================================================================
        .modelContainer(for: TodoItem.self)
    }
}
