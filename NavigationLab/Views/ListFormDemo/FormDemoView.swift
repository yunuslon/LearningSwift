//
//  FormDemoView.swift
//  NavigationLab
//
//  Created by M Yunus on 10/08/26.
//

import SwiftUI

// ============================================================================
// Demo Form — container untuk input settings/preferences.
//
// ~ Analog React Native:
//   - ScrollView + Section + TextInput + Switch + Picker (manual styling)
//   - Atau library seperti react-native-settings-list
//
// Form di SwiftUI = List dengan styling khusus untuk input.
// Otomatis grouped, otomatis section styling, otomatis label alignment.
// Sangat cocok untuk: settings, profile edit, filter form.
// ============================================================================
struct FormDemoView: View {

    // --- State untuk semua input ---
    @State private var username = ""
    @State private var email = ""
    @State private var age = 25
    @State private var notificationsOn = true
    @State private var darkModeOn = false
    @State private var selectedColor = "Blue"
    @State private var birthDate = Date()
    @State private var volume = 50.0
    @State private var selectedFruit = "Apel"

    let colors = ["Red", "Blue", "Green", "Purple", "Orange"]
    let fruits = ["Apel", "Mangga", "Jeruk", "Pisang", "Anggur"]

    var body: some View {
        Form {

            // ============================================================
            // SECTION 1: TextField — input teks
            // ~ Analog: <TextInput placeholder="..." value={x} onChangeText={setX} />
            // ============================================================
            Section("Text Input") {
                // TextField = TextInput di RN.
                // $username = binding dua arah.
                TextField("Username", text: $username)
                TextField("Email", text: $email)
                    // .keyboardType = keyboardType di RN
                    .keyboardType(.emailAddress)
                    // .textContentType = autoComplete hint di RN
                    .textContentType(.emailAddress)
                    // .textInputAutocapitalization = autoCapitalize di RN
                    .textInputAutocapitalization(.never)
            }

            // ============================================================
            // SECTION 2: Toggle — switch on/off
            // ~ Analog: <Switch value={x} onValueChange={setX} />
            // ============================================================
            Section("Toggle (Switch)") {
                Toggle("Notifications", isOn: $notificationsOn)
                Toggle("Dark Mode", isOn: $darkModeOn)
            }

            // ============================================================
            // SECTION 3: Stepper — angka naik/turun
            // ~ Analog: custom component + / - button di RN
            // ============================================================
            Section("Stepper") {
                Stepper("Umur: \(age)", value: $age, in: 1...100)
            }

            // ============================================================
            // SECTION 4: Slider — range value
            // ~ Analog: <Slider value={volume} onValueChange={setVolume} />
            // ============================================================
            Section("Slider") {
                VStack {
                    Slider(value: $volume, in: 0...100, step: 1)
                    Text("Volume: \(Int(volume))%")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            // ============================================================
            // SECTION 5: Picker — pilih dari opsi
            // ~ Analog: <Picker> di RN atau ActionSheet / BottomSheet select
            //
            // Style bisa: .menu (dropdown), .wheel, .segmented, .inline
            // ============================================================
            Section("Picker") {
                // .menu = dropdown (default di Form)
                // ~ Analog: dropdown select / ActionSheet di RN
                Picker("Warna favorit", selection: $selectedColor) {
                    ForEach(colors, id: \.self) { color in
                        Text(color).tag(color)
                    }
                }

                // .segmented = segmented control (horizontal tabs)
                // ~ Analog: SegmentedControl di RN
                Picker("Buah", selection: $selectedFruit) {
                    ForEach(fruits, id: \.self) { fruit in
                        Text(fruit).tag(fruit)
                    }
                }
                .pickerStyle(.segmented)
            }

            // ============================================================
            // SECTION 6: DatePicker — pilih tanggal
            // ~ Analog: react-native-datetimepicker
            // ============================================================
            Section("DatePicker") {
                // displayedComponents: .date = hanya tanggal (tanpa waktu)
                // .hourAndMinute = waktu saja, [.date, .hourAndMinute] = keduanya
                DatePicker("Tanggal lahir", selection: $birthDate, displayedComponents: .date)
            }

            // ============================================================
            // SECTION 7: Button dalam Form
            // ============================================================
            Section {
                Button("Simpan") {
                    // submit form
                }
                .frame(maxWidth: .infinity)

                Button("Reset", role: .destructive) {
                    username = ""
                    email = ""
                    age = 25
                    notificationsOn = true
                    darkModeOn = false
                }
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Form Demo")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        FormDemoView()
    }
}
