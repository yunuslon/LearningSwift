//
//  LocalStateView.swift
//  NavigationLab
//
//  Created by M Yunus on 06/08/26.
//

import SwiftUI

// Demo @State — state lokal yang dimiliki view sendiri.
// ~ PERSIS analog useState di React Native:
//   const [count, setCount] = useState(0)
//   const [isOn, setIsOn] = useState(false)
//   const [text, setText] = useState("")

struct LocalStateView: View {

    // @State = useState untuk nilai SEDERHANA (Int, Bool, String, dll).
    // `private` = hanya dipakai di dalam struct ini (best practice).
    // SwiftUI menyimpan nilainya selama view hidup (tidak hilang saat re-render).
    // ~ Analog: const [count, setCount] = useState(0)
    @State private var count: Int = 0

    // ~ Analog: const [isOn, setIsOn] = useState(false)
    @State private var isOn: Bool = false

    // ~ Analog: const [text, setText] = useState("")
    @State private var text: String = ""

    var body: some View {
        // Form = container dengan style "grouped list" — cocok untuk settings/input.
        // ~ Analog: ScrollView + View di RN (tapi dengan style bawaan iOS).
        Form {
            // --- SECTION 1: Counter (Int state) ---
            Section("Counter — analog useState(0)") {

                // Text = tampilan nilai state saat ini.
                Text("Count: \(count)")
                    .font(.title2)

                // HStack = Row di RN — susun child secara horizontal.
                HStack {
                    Button("−") { decrement() }
                        .buttonStyle(.bordered)

                    Button("+") { count += 1 }
                        // Mutasi langsung ke @State — SwiftUI trigger re-render otomatis.
                        // ~ Analog: setCount(count + 1)
                        .buttonStyle(.bordered)

                    Button("Reset") { count = 0 }
                        .buttonStyle(.bordered)
                        .tint(.red)
                }

                Text("Di RN: const [count, setCount] = useState(0)")
                    .font(.caption)
                    .foregroundStyle(.secondary)

            }

            // --- SECTION 2: Toggle (Bool state) ---
            Section("Toggle — analog useState(false)") {

                // Toggle = Switch di RN.
                // `$isOn` = dollar sign → dua arah (binding): Toggle BACA dan TULIS isOn.
                // ~ Analog: <Switch value={isOn} onValueChange={setIsOn} />
                Toggle("Dark Mode", isOn: $isOn)

                Text("Nilai: \(isOn ? "ON" : "OFF")")
                    .foregroundStyle(isOn ? .green : .red)

                Text("Di RN: const [isOn, setIsOn] = useState(false)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            // --- SECTION 3: TextField (String state) ---
            Section("TextField — analog useState(\"\")") {

                // TextField = TextInput di RN.
                // `$text` = binding dua arah: TextField baca & tulis `text`.
                // ~ Analog: <TextInput value={text} onChangeText={setText} />
                TextField("Ketik sesuatu...", text: $text)

                if !text.isEmpty {
                    Text("Kamu mengetik: \(text)")
                        .foregroundStyle(.blue)
                }

                Text("Di RN: const [text, setText] = useState(\"\")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

        }
        .navigationTitle("@State (useState)")
        .navigationBarTitleDisplayMode(.inline)
    }

    // Fungsi private = helper method dalam struct.
    // ~ Analog: function di dalam component React.
    private func decrement() {
        if count > 0 { count -= 1 }
    }

}

#Preview {
    NavigationStack{
        LocalStateView()
    }
}
