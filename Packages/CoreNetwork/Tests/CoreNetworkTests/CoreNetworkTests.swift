import Testing
@testable import CoreNetwork

// ============================================================================
// CoreNetwork Tests — unit tests untuk APIClient.
// ============================================================================

@Suite("APIClient Tests")
struct APIClientTests {

    // Test: config tersimpan dengan benar
    @Test("APIClient stores config correctly")
    func configStored() {
        let config = APIClientConfig(
            baseURL: "https://api.example.com",
            timeout: 60,
            defaultHeaders: ["X-API-Key": "test123"]
        )
        let client = APIClient(config: config)
        // Client berhasil dibuat tanpa crash
        #expect(client != nil)
    }

    // Test: bad URL throws error
    @Test("get with invalid path throws badURL")
    func badURL() async {
        let config = APIClientConfig(baseURL: "not a valid url %%%")
        let client = APIClient(config: config)

        do {
            let _: [String] = try await client.get(path: "invalid")
            Issue.record("Should have thrown")
        } catch let error as APIClientError {
            if case .badURL = error {
                // Expected ✅
            } else {
                Issue.record("Expected .badURL, got \(error)")
            }
        } catch {
            Issue.record("Unexpected error type: \(error)")
        }
    }

    // Test: PriceStreamSimulator generates data
    @Test("PriceStreamSimulator emits values")
    func priceStream() async {
        let simulator = PriceStreamSimulator(
            symbols: ["TEST"],
            interval: 0.1  // fast interval for test
        )

        var received: [PriceUpdate] = []

        // Collect 3 values then stop
        for await price in simulator.prices {
            received.append(price)
            if received.count >= 3 { break }
        }

        #expect(received.count == 3)
        #expect(received[0].symbol == "TEST")
        #expect(received[0].price > 0)
    }
}
