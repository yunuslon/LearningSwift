//
//  Step.swift
//  NavigationLab
//
//  Created by M Yunus on 04/08/26.
//

import Foundation

// Step = enum yang dipakai sebagai "route" untuk programmatic navigation.
// ~ Analog dengan union type route name di React Navigation:
//   type StepRoute = 'Step 1' | 'Step 2' | 'Step 3'
//
// - String: setiap case punya rawValue string (bisa ditampilkan langsung).
// - Hashable: bisa jadi nilai di NavigationPath (syarat navigationDestination).
// - CaseIterable: bisa di-iterate (berguna untuk preview / daftar pilihan).
enum Step: String, Hashable, CaseIterable {
    case one = "Step 1"
    case two = "Step 2"
    case three = "Step 3"
}
