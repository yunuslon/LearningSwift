//
//  CounterStore.swift
//  NavigationLab
//
//  Created by M Yunus on 06/08/26.
//

import Foundation


// @Observable = macro iOS 17+ untuk membuat class "reaktif".
// SwiftUI akan otomatis re-render view yang MEMBACA properti ini
// ketika nilainya berubah — tanpa perlu @Published.
// ~ Analog: Zustand store atau useReducer di React Native.
//
// Pattern LAMA (iOS 13-16) yang sering muncul di tutorial lama:
//   class CounterStore: ObservableObject {
//     @Published var count = 0
//   }
// Sekarang cukup @Observable — lebih simple.

@Observable
class CounterStore {
    
    // Properti reaktif: setiap view yang membaca `count`
    // akan otomatis re-render saat nilainya berubah.
    // ~ Analog: state di dalam Zustand store { count: 0 }
    var count: Int = 0
    
    // Method = action/setter di store.
    // ~ Analog: actions di Zustand: increment: () => set(s => s.count + 1)
    func increment() {
        count += 1
    }
    
    func decrement() {
        // max 0 supaya tidak negatif
        count = max(0, count - 1)
    }
    
    // ~ Analog: dispatch({ type: 'RESET' }) atau store.getState().reset()
    func reset() {
        count = 0
    }
}
