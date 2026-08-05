//
//  SheetDemoView.swift
//  NavigationLab
//
//  Created by M Yunus on 04/08/26.
//

import SwiftUI

// SheetDemoView = demo semua cara menampilkan modal/sheet.
struct SheetDemoView: View {

    // @State = LOCAL STATE, persis useState di React.
    // Setiap kali nilai berubah → SwiftUI otomatis re-render body.
    @State private var showSheet = false
    @State private var selectedItem: Item?

    let items: [Item] = [
        Item(id: 1, title: "First", subtitle: "First item"),
        Item(id: 2, title: "Second", subtitle: "Second item"),
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {

                // Cara 1: BOOLEAN-based sheet (paling sederhana).
                Button("Show Simple Modal") {
                    showSheet = true
                }

                // Cara 2: ITEM-based sheet (disarankan untuk data).
                // ForEach = map() di React untuk me-render list dari data.
                // Item butuh Identifiable supaya bisa diidentifikasi (seperti key prop).
                ForEach(items) { item in
                    Button("Show \(item.title)") {
                        selectedItem = item
                    }
                }
            }
            .navigationTitle("Sheet Demo")

            // .sheet(isPresented:) = modal yang dikontrol boolean.
            // ~ Analog dengan <Modal visible={showSheet}>.
            // Prefix `$` = TWO-WAY BINDING ke @State: SwiftUI otomatis set false
            // saat sheet di-dismiss user (mis. swipe down) — tanpa kita manual.
            .sheet(isPresented: $showSheet) {
                SimpleModalView()
            }

            // .sheet(item:) = modal yang dikontrol DATA (lebih robust).
            // Saat selectedItem != nil → tampil; saat nil → otomatis dismiss.
            // ~ Analog: selectedItem === null ? null : <Modal item={selectedItem}>.
            .sheet(item: $selectedItem) { item in
                ItemModalView(item: item)
            }
        }
    }
}

#Preview {
    SheetDemoView()
}
