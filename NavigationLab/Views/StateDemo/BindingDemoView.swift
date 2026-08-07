//
//  BindingDemoView.swift
//  NavigationLab
//
//  Created by M Yunus on 06/08/26.
//

import SwiftUI

// Demo @Binding — "lift state up" dari child ke parent.
// ~ Analog pola RN:
//   Parent: const [name, setName] = useState("")
//   Child:  <NameInput value={name} onChange={setName} />

// --- CHILD VIEW ---
// NameInputView menerima @Binding, bukan @State.
// Artinya: ia tidak MEMILIKI state ini — ia hanya "meminjam" milik parent.
// ~ Analog: props { value, onChange } di functional component RN.

struct NameInputView: View {

    // @Binding = koneksi dua arah ke state yang DIMILIKI parent.
    // Tidak ada nilai default — parent yang memberi nilainya.
    // ~ Analog: props.value + props.onChange (tapi dua arah sekaligus).
    @Binding var name: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Child Component:")
                .font(.caption)
                .foregroundStyle(.secondary)

            // $name = forward binding ke TextField.
            // Perubahan di TextField → update `name` di parent OTOMATIS.
            // ~ Analog: onChangeText={onChange} value={value}
            TextField("Masukkan nama...", text: $name)
                .textFieldStyle(.roundedBorder)

            Text("Nilai dari binding: \"\(name)\"")
                .font(.caption)
                .foregroundStyle(.blue)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
}

// --- PARENT VIEW ---
struct BindingDemoView: View {

    // @State DIMILIKI oleh parent.
    // ~ Analog: const [name, setName] = useState("")
    @State private var name: String = ""
    @State private var score: Int = 0

    var body: some View {
        Form {
            Section("Lift State Up") {

                // Kirim binding ($name) ke child — bukan nilai (name).
                // Dollar sign ($) = ambil binding wrapper-nya, bukan nilai.
                // ~ Analog: <NameInputView value={name} onChange={setName} />
                NameInputView(name: $name)

                Text("Parent membaca: \"\(name)\"")
                    .font(.headline)
            }

            Section("Binding ke Stepper") {

                // Stepper juga butuh Binding karena ia mengubah nilai.
                // ~ Analog: <Slider value={score} onValueChange={setScore} />
                Stepper("Score: \(score)", value: $score, in: 0...100, step: 5)

                Text("Di RN: <Slider value={score} onValueChange={v => setScore(v)} />")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Rangkuman") {
                Text("@State = useState (PEMILIK state)")
                Text("@Binding = prop value+onChange (PEMINJAM state)")
                Text("$variable = ambil Binding-nya (bukan nilai)")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .navigationTitle("@Binding (lift state up)")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        BindingDemoView()
    }
}
