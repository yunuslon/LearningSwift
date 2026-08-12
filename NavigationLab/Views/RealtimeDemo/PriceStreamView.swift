//
//  PriceStreamView.swift
//  NavigationLab
//
//  Created by M Yunus on 11/08/26.
//

import SwiftUI

// ============================================================================
// PriceStreamView — demo AsyncStream untuk real-time data (harga saham).
//
// ~ Analog React Native:
//   - socket.io: socket.on('price_update', (data) => setPrices(prev => [...]))
//   - RxJS: priceStream$.subscribe(price => updateState(price))
//   - EventSource / SSE: new EventSource('/stream').onmessage = handler
//
// Di SwiftUI:
//   - AsyncStream = Observable yang emit value seiring waktu
//   - `for await price in stream { }` = subscribe (auto-cancel saat view hilang)
//   - `.task { }` = lifecycle-aware (cancel otomatis)
//
// PATTERN:
//   1. PriceStreamSimulator menghasilkan AsyncStream<PriceUpdate>
//   2. View consume stream di `.task { }`
//   3. Setiap value baru → update @State → UI re-render
//   4. View hilang → .task cancel → stream stop
//
// REAL APP (MIFX):
//   Ganti PriceStreamSimulator dengan WebSocketClient yang connect ke
//   market data server: wss://market.mifx.com/prices
// ============================================================================
struct PriceStreamView: View {

    // State: harga terakhir per simbol.
    // ~ Analog: const [prices, setPrices] = useState<Record<string, PriceUpdate>>({})
    @State private var latestPrices: [String: PriceData] = [:]

    // State: history untuk chart sederhana
    @State private var priceHistory: [PriceData] = []

    // State: streaming aktif atau tidak
    @State private var isStreaming = false

    // Max history items (untuk performance)
    private let maxHistory = 20

    // Simulator (di production: ganti dengan WebSocketClient)
    private let simulator = PriceStreamSimulator(interval: 1.0)

    var body: some View {
        VStack(spacing: 0) {

            // === STATUS BAR ===
            HStack {
                Circle()
                    .fill(isStreaming ? Color.green : Color.red)
                    .frame(width: 8, height: 8)
                Text(isStreaming ? "LIVE" : "DISCONNECTED")
                    .font(.caption)
                    .foregroundStyle(isStreaming ? .green : .red)
                Spacer()
                Text("\(latestPrices.count) symbols")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(.systemGray6))

            // === PRICE LIST ===
            List {
                // Harga terakhir per simbol
                Section("Live Prices") {
                    if latestPrices.isEmpty {
                        Text("Menunggu data...")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(
                            latestPrices.sorted(by: { $0.key < $1.key }),
                            id: \.key
                        ) { symbol, data in
                            HStack {
                                Text(symbol)
                                    .font(.headline)
                                    .frame(width: 60, alignment: .leading)
                                Spacer()
                                VStack(alignment: .trailing) {
                                    Text(String(format: "$%.2f", data.price))
                                        .font(.system(.body, design: .monospaced))
                                    HStack(spacing: 4) {
                                        Image(systemName: data.change >= 0 ? "arrow.up.right" : "arrow.down.right")
                                            .font(.caption2)
                                        Text(String(format: "%+.2f", data.change))
                                            .font(.caption)
                                    }
                                    .foregroundStyle(data.change >= 0 ? .green : .red)
                                }
                            }
                        }
                    }
                }

                // History (last N updates)
                Section("Recent Updates (\(priceHistory.count))") {
                    ForEach(priceHistory.suffix(10).reversed()) { item in
                        HStack {
                            Text(item.symbol)
                                .font(.caption)
                                .frame(width: 50, alignment: .leading)
                            Text(String(format: "$%.2f", item.price))
                                .font(.system(.caption, design: .monospaced))
                            Spacer()
                            Text(item.timestamp, style: .time)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                // Penjelasan
                Section("Cara kerja") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("1. PriceStreamSimulator → AsyncStream<PriceUpdate>")
                        Text("2. .task { for await price in stream { } }")
                        Text("3. Update @State → UI re-render otomatis")
                        Text("4. View hilang → .task cancel → stream stop")
                        Text("")
                        Text("Production: ganti simulator dengan WebSocketClient")
                        Text("wss://market.server.com/prices")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Price Stream")
        .navigationBarTitleDisplayMode(.inline)
        // =====================================================================
        // .task = subscribe ke stream saat view muncul.
        // Otomatis CANCEL saat view hilang (seperti componentWillUnmount).
        //
        // ~ Analog RN:
        //   useEffect(() => {
        //     const sub = priceStream.subscribe(price => update(price))
        //     return () => sub.unsubscribe()  // cleanup
        //   }, [])
        //
        // Di SwiftUI: .task otomatis handle subscribe + cleanup.
        // =====================================================================
        .task {
            isStreaming = true
            // `for await` = consume stream — setiap kali ada value baru, loop body dijalankan.
            // Loop OTOMATIS berhenti saat task di-cancel (view disappear).
            for await update in simulator.prices {
                // Update harga terakhir per simbol
                latestPrices[update.symbol] = PriceData(
                    symbol: update.symbol,
                    price: update.price,
                    change: update.change,
                    timestamp: update.timestamp
                )

                // Tambah ke history (cap di maxHistory)
                priceHistory.append(PriceData(
                    symbol: update.symbol,
                    price: update.price,
                    change: update.change,
                    timestamp: update.timestamp
                ))
                if priceHistory.count > maxHistory {
                    priceHistory.removeFirst()
                }
            }
            // Kalau keluar loop (stream selesai / cancel):
            isStreaming = false
        }
    }
}

// Local model (bukan dari CoreNetwork package — karena belum di-link ke main app)
struct PriceData: Identifiable {
    let id = UUID()
    let symbol: String
    let price: Double
    let change: Double
    let timestamp: Date
}

// Local simulator (mirror dari CoreNetwork package — untuk demo tanpa SPM link)
struct PriceStreamSimulator {
    let symbols = ["AAPL", "GOOGL", "MSFT", "TSLA"]
    let interval: TimeInterval

    var prices: AsyncStream<PriceUpdate> {
        AsyncStream { continuation in
            let task = Task {
                var basePrices: [String: Double] = [:]
                for symbol in symbols {
                    basePrices[symbol] = Double.random(in: 100...500)
                }

                while !Task.isCancelled {
                    let symbol = symbols.randomElement() ?? "AAPL"
                    let current = basePrices[symbol] ?? 100
                    let changePercent = Double.random(in: -0.02...0.02)
                    let change = current * changePercent
                    let newPrice = current + change
                    basePrices[symbol] = newPrice

                    continuation.yield(PriceUpdate(
                        symbol: symbol,
                        price: newPrice,
                        change: change,
                        timestamp: Date()
                    ))

                    try? await Task.sleep(for: .seconds(interval))
                }
            }
            continuation.onTermination = { @Sendable _ in task.cancel() }
        }
    }

    struct PriceUpdate {
        let symbol: String
        let price: Double
        let change: Double
        let timestamp: Date
    }
}

#Preview {
    NavigationStack {
        PriceStreamView()
    }
}
