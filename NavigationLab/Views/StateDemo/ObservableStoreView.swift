//
//  ObservableStoreView.swift
//  NavigationLab
//
//  Created by M Yunus on 06/08/26.
//

import SwiftUI

// Demo @Observable store — state di luar component (external store).
// ~ Analog: Zustand store yang dipakai oleh component.
struct ObservableStoreView: View {

    // @State menyimpan instance store — VIEW ini yang MEMILIKI store-nya.
    // Gunakan pola ini kalau store hanya dipakai di satu view tree.
    // ~ Analog: const store = useCounterStore() (Zustand, store lokal)
    //
    // Pattern LAMA (iOS 13-16):
    //   @StateObject private var store = CounterStore()
    // iOS 17+ cukup:
    //   @State private var store = CounterStore()
    @State private var store = CounterStore()

    var body: some View {
        Form {

            Section("Store via @State") {
                Text("Count: \(store.count)")
                    .font(.largeTitle)
                    .frame(maxWidth: .infinity, alignment: .center)

                HStack(spacing: 16) {
                    Button("−") { store.decrement() }
                        .buttonStyle(.bordered)
                    Button("+") { store.increment() }
                        .buttonStyle(.bordered)
                        .tint(.green)
                    Button("Reset") { store.reset() }
                        .buttonStyle(.bordered)
                        .tint(.red)
                }
                .frame(maxWidth: .infinity, alignment: .center)

                Text("Analog: store.increment() di Zustand action")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("@Bindable — two-way binding ke property store") {

                // @Bindable membungkus @Observable object agar propertinya
                // bisa dipakai sebagai Binding ($) langsung ke UI control.
                // ~ Tidak ada analog persis di RN — mirip ref.current tapi reaktif.
                let bindableStore = Bindable(store)

                // $bindableStore.count = Binding<Int> langsung ke store.count
                // Stepper baca & tulis count di store secara langsung.
                Stepper(
                    "Count via Bindable: \(store.count)",
                    value: bindableStore.count,
                    in: 0...100
                )

                Text("@Bindable: buat binding langsung ke @Observable property")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Kapan pakai apa") {
                Text(
                    "@State var store = Store()  → view MEMILIKI store (lokal)"
                )
                Text(
                    "@Environment(Store.self)   → store DIINJEKSI dari parent (global)"
                )
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .navigationTitle("@Observable Store")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        ObservableStoreView()
    }
}
