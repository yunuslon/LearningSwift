//
//  AuthFlowView.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import SwiftUI

// ============================================================================
// AuthFlowView — demo conditional rendering berdasarkan auth state.
//
// PATTERN UTAMA: switch state → tampilkan view berbeda.
// Ini cara SwiftUI melakukan "protected routes" / "auth guard".
//
// ~ Analog React Navigation:
//   function RootNavigator() {
//     const { state } = useAuthStore()
//     return (
//       <Stack.Navigator>
//         {state.status === 'authenticated' ? (
//           <Stack.Screen name="Protected" component={ProtectedScreen} />
//         ) : (
//           <Stack.Screen name="Login" component={LoginScreen} />
//         )}
//       </Stack.Navigator>
//     )
//   }
//
// Di SwiftUI: switch berdasarkan authStore.state.
// Saat state berubah (login/logout), SwiftUI OTOMATIS ganti view
// — tidak perlu navigation.reset() atau popToTop().
// ============================================================================
struct AuthFlowView: View {

    // AuthStore dari environment (diinject di AuthDemoNavigation).
    @Environment(AuthStore.self) private var authStore

    var body: some View {
        // Switch berdasarkan auth state — ini "router" nya.
        Group {
            switch authStore.state {

            // --- Belum dicek: loading awal ---
            case .idle:
                ProgressView("Checking auth...")
                    .task {
                        // Cek token di Keychain saat pertama muncul.
                        // ~ Analog: useEffect(() => { checkAuth() }, [])
                        authStore.checkAuth()
                    }

            // --- Sedang proses login ---
            case .loading:
                VStack(spacing: 12) {
                    ProgressView()
                    Text("Authenticating...")
                        .foregroundStyle(.secondary)
                }

            // --- Sudah login → tampilkan protected content ---
            case .authenticated:
                ProtectedView()

            // --- Belum login → tampilkan login form ---
            case .unauthenticated:
                LoginView()

            // --- Error (login gagal) → tetap di login form + error ---
            case .error:
                LoginView()
            }
        }
        .navigationTitle("Auth Flow")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        AuthFlowView()
            .environment(AuthStore())
    }
}
