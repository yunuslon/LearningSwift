//
//  Item.swift
//  NavigationLab
//
//  Created by M Yunus on 04/08/26.
//

import Foundation

// Item = model/data class.
// ~ Analog dengan interface Item di TypeScript.
//
// - Identifiable: wajib punya properti `id`, sehingga bisa dipakai di ForEach
//   (seperti key prop di React untuk list rendering).
// - Hashable: bisa dibandingkan & diidentifikasi secara unik.
//   DIBUTUHKAN untuk navigationDestination — SwiftUI memakai Hashable
//   untuk mengetahui cara mencocokkan nilai di navigation path ke screen.
struct Item: Identifiable, Hashable {
    let id: Int
    let title: String
    let subtitle: String
}
