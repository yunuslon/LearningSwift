//
//  AppRouter.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import SwiftUI

// ============================================================================
// AppRouter = centralized navigation manager.
//
// ~ Analog React Navigation:
//   - navigationRef (global navigation reference)
//   - navigation.navigate('PostDetail', { post })
//   - navigation.goBack()
//   - navigation.reset({ routes: [{ name: 'Home' }] })
//
// KENAPA ROUTER TERPISAH DARI VIEW?
//
// 1. Navigasi bisa dipicu dari MANAPUN (ViewModel, Service, deep link)
//    — tidak tergantung pada View tertentu
// 2. Testable — bisa test "apakah router navigate ke screen yang benar?"
// 3. Deep link — parse URL → router.navigate(destination)
// 4. Analytics — track screen view di satu tempat
//
// PATTERN DI SWIFTUI:
//   - AppRouter menyimpan NavigationPath (@Observable)
//   - View membaca path dari router (NavigationStack(path: $router.path))
//   - Router method: navigate(), goBack(), popToRoot()
//   - View hanya RENDER — tidak tahu logic navigasi
//
// Di UIKit, pattern ini disebut "Coordinator". Di SwiftUI, lebih tepat
// disebut "Router" karena tidak manage lifecycle ViewController.
// ============================================================================
@MainActor
@Observable
class AppRouter {

    // NavigationPath = stack navigasi (array destinasi).
    // Setiap push menambah item, pop mengurangi.
    // ~ Analog: navigation state stack di React Navigation
    var path = NavigationPath()

    // =========================================================================
    // MARK: - Navigate (push screen baru ke stack)
    //
    // ~ Analog: navigation.navigate('PostDetail', { post })
    //
    // Generic constraint `Hashable` karena NavigationPath butuh Hashable values.
    // =========================================================================
    func navigate(to destination: Destination) {
        path.append(destination)
    }

    // =========================================================================
    // MARK: - Go Back (pop 1 screen)
    //
    // ~ Analog: navigation.goBack()
    // =========================================================================
    func goBack() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    // =========================================================================
    // MARK: - Pop to Root (kembali ke root screen)
    //
    // ~ Analog: navigation.reset({ index: 0, routes: [{ name: 'Home' }] })
    //           atau navigation.popToTop()
    // =========================================================================
    func popToRoot() {
        path = NavigationPath()
    }

    // =========================================================================
    // MARK: - Replace (reset stack dengan destination baru)
    //
    // ~ Analog: navigation.reset({ routes: [{ name: 'NewRoot' }] })
    // Berguna saat login → reset ke Home, atau deep link.
    // =========================================================================
    func reset(to destination: Destination) {
        path = NavigationPath()
        path.append(destination)
    }

    // =========================================================================
    // MARK: - Deep Link Support (parse URL → navigate)
    //
    // ~ Analog: Linking.getInitialURL() / Linking.addEventListener() di RN
    //
    // Contoh: myapp://posts/5 → navigate ke PostDetail
    // Ini placeholder — di real app, parse dari URL/push notification.
    // =========================================================================
    func handleDeepLink(url: URL) {
        // Contoh parsing sederhana
        let components = url.pathComponents

        if components.contains("posts") {
            navigate(to: .postList)
        } else if components.contains("login") {
            navigate(to: .login)
        }
        // Extend sesuai kebutuhan app
    }
}
