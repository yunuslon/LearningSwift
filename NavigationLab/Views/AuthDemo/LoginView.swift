//
//  LoginView.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import SwiftUI

// ============================================================================
// LoginView — form login sederhana.
//
// ~ Analog React Native:
//   function LoginScreen({ navigation }) {
//     const { login, state } = useAuthStore()
//     const [email, setEmail] = useState('')
//     const [password, setPassword] = useState('')
//     return (
//       <View>
//         <TextInput value={email} onChangeText={setEmail} />
//         <TextInput value={password} secureTextEntry />
//         {state.status === 'error' && <Text>{state.message}</Text>}
//         <Button title="Login" onPress={() => login(email, password)} />
//       </View>
//     )
//   }
// ============================================================================
struct LoginView: View {

    // AuthStore dari environment (diinject di parent).
    // ~ Analog: const { login, state } = useAuthStore()
    @Environment(AuthStore.self) private var authStore

    // State lokal untuk form input.
    @State private var email = ""
    @State private var password = ""

    // Computed: cek apakah sedang loading.
    private var isLoading: Bool {
        if case .loading = authStore.state { return true }
        return false
    }

    // Computed: ambil error message (nil kalau bukan state error).
    private var errorMessage: String? {
        if case .error(let msg) = authStore.state { return msg }
        return nil
    }

    var body: some View {
        VStack(spacing: 32) {

            Spacer()

            // --- Header ---
            VStack(spacing: 8) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.blue)
                Text("NavigationLab")
                    .font(.title)
                    .bold()
                Text("Demo Auth Flow")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            // --- Form ---
            VStack(spacing: 16) {
                // Email field
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding(12)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)

                // Password field
                // SecureField = TextInput secureTextEntry (karakter di-mask).
                // ~ Analog: <TextInput secureTextEntry value={password} />
                SecureField("Password", text: $password)
                    .textContentType(.password)
                    .padding(12)
                    .background(Color(.systemGray6))
                    .cornerRadius(10)

                // Error message (hanya tampil kalau ada error)
                if let error = errorMessage {
                    HStack {
                        Image(systemName: "exclamationmark.circle.fill")
                        Text(error)
                    }
                    .font(.caption)
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }

            // --- Login Button ---
            Button {
                Task {
                    await authStore.login(email: email, password: password)
                }
            } label: {
                HStack(spacing: 8) {
                    if isLoading {
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(0.8)
                    }
                    Text(isLoading ? "Logging in..." : "Login")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
            }
            .buttonStyle(.borderedProminent)
            .disabled(isLoading || email.isEmpty || password.isEmpty)

            // --- Hint ---
            VStack(spacing: 4) {
                Text("Demo: masukkan email apapun")
                Text("Password: 123456")
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            Spacer()
        }
        .padding(.horizontal, 24)
        .navigationBarHidden(true)
    }
}

#Preview {
    LoginView()
        .environment(AuthStore())
}
