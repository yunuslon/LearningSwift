//
//  UsersViewModel.swift
//  NavigationLab
//
//  Created by M Yunus on 09/08/26.
//

import Foundation

// UsersViewModel — sama persis polanya dengan PostsViewModel.
// Demo bahwa pola LoadState + @Observable bisa dipakai ulang untuk endpoint apapun.
// ~ Analog: fungsi custom hook useUsersViewModel() di React.
@MainActor
@Observable
class UsersViewModel {

    // Pakai pola LoadState yang sama — konsisten antar ViewModel.
    enum LoadState {
        case idle
        case loading
        case loaded([User])
        case error(String)
    }

    var state: LoadState = .idle

    func loadUsers() async {
        state = .loading
        do {
            let users: [User] = try await APIService.fetch(path: "/users")
            state = .loaded(users)
        } catch {
            state = .error(error.localizedDescription)
        }
    }
}
