//
//  ProfileView.swift
//  NavigationLab
//
//  Created by M Yunus on 04/08/26.
//

import SwiftUI

// ProfileView = screen sederhana.
// ~ Analog dengan ProfileScreen component di React Navigation.
struct ProfileView: View {

    var body: some View {
        Text("This is Profile Screen")
            // .navigationTitle = options.title di React Navigation.
            // Menampilkan judul di navigation bar + dipakai sebagai label back button.
            .navigationTitle("Profile")
    }
}

#Preview {
    ProfileView()
}
