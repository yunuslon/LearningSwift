//
//  PriceStreamSimulator.swift
//  CoreNetwork
//
// ============================================================================
// PriceStreamSimulator = simulasi real-time price data (tanpa server).
//
// ~ Analog: mock WebSocket server untuk development
//   Seperti MSW (Mock Service Worker) tapi untuk WebSocket.
//
// Di production, ini diganti dengan WebSocketClient yang connect ke server nyata.
// Untuk belajar AsyncStream pattern, simulasi ini cukup.
//
// Menghasilkan harga random setiap interval — mirip market data feed.
// Consumer pakai `for await price in simulator.prices { }`.
// ============================================================================

import Foundation

// Model harga
public struct PriceUpdate: Sendable {
    public let symbol: String
    public let price: Double
    public let change: Double     // perubahan dari harga sebelumnya
    public let timestamp: Date

    public init(symbol: String, price: Double, change: Double, timestamp: Date = Date()) {
        self.symbol = symbol
        self.price = price
        self.change = change
        self.timestamp = timestamp
    }
}

// ============================================================================
// PriceStreamSimulator
// ============================================================================
public final class PriceStreamSimulator: Sendable {

    private let symbols: [String]
    private let interval: TimeInterval

    // Init dengan daftar simbol dan interval update.
    // ~ Analog: subscribe to symbols ['AAPL', 'GOOGL'] every 1s
    public init(symbols: [String] = ["AAPL", "GOOGL", "MSFT", "TSLA"], interval: TimeInterval = 1.0) {
        self.symbols = symbols
        self.interval = interval
    }

    // =========================================================================
    // prices — AsyncStream yang emit PriceUpdate setiap interval.
    //
    // ~ Analog RxJS:
    //   interval(1000).pipe(
    //     map(() => generateRandomPrice()),
    //   )
    //
    // ~ Analog socket.io:
    //   socket.on('price_update', (data) => { ... })
    //
    // Consumer:
    //   for await price in simulator.prices {
    //     updateUI(price)
    //   }
    //
    // PENTING: stream otomatis berhenti saat:
    //   1. Consumer cancel (break dari loop / Task cancel)
    //   2. View hilang dari layar (.task otomatis cancel)
    // =========================================================================
    public var prices: AsyncStream<PriceUpdate> {
        AsyncStream { continuation in
            // Task = background loop yang generate harga.
            let task = Task {
                // Base prices (starting point)
                var basePrices: [String: Double] = [:]
                for symbol in symbols {
                    basePrices[symbol] = Double.random(in: 100...500)
                }

                // Loop: generate harga baru setiap interval.
                // `while !Task.isCancelled` = terus jalan sampai di-cancel.
                // ~ Analog: setInterval(() => emit(), 1000) + clearInterval on unmount
                while !Task.isCancelled {
                    // Random symbol
                    let symbol = symbols.randomElement() ?? "AAPL"
                    let currentPrice = basePrices[symbol] ?? 100

                    // Random change (-2% to +2%)
                    let changePercent = Double.random(in: -0.02...0.02)
                    let change = currentPrice * changePercent
                    let newPrice = currentPrice + change

                    // Update base
                    basePrices[symbol] = newPrice

                    // Emit ke stream
                    let update = PriceUpdate(
                        symbol: symbol,
                        price: newPrice,
                        change: change
                    )
                    continuation.yield(update)

                    // Wait interval
                    try? await Task.sleep(for: .seconds(interval))
                }
            }

            // Cleanup: cancel task saat stream di-terminate.
            continuation.onTermination = { @Sendable _ in
                task.cancel()
            }
        }
    }
}
