//
//  NavigationLabApp.swift
//  NavigationLab
//
//  Created by M Yunus on 04/08/26.
//

import SwiftUI

// @main menandakan file ini adalah ENTRY POINT aplikasi.
// ~ Analog dengan index.js + AppRegistry.registerComponent di React Native.
// Swift akan mengeksekusi struct App ini paling pertama saat app dijalankan.
@main
struct NavigationLabApp: App {

    // `body` di sini mendefinisikan "Scene" — unit dari user interface.
    // ~ Analog dengan App() component yang membungkus seluruh aplikasi di RN.
    var body: some Scene {

        // WindowGroup = container utama app di iOS.
        // Isinya adalah ROOT VIEW (komponen paling atas hierarki).
        // ContentView di sini = App.tsx / index.js kamu.
        WindowGroup {
            ContentView()
        }
    }
}
