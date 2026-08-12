//
//  WebSocketClient.swift
//  CoreNetwork
//
// ============================================================================
// WebSocketClient = real-time bidirectional communication.
//
// ~ Analog React Native:
//   - socket.io-client: io('wss://server.com')
//   - new WebSocket('wss://server.com')
//   - RxJS Observable dari WebSocket
//
// Di Swift, real-time data diterima lewat AsyncStream — sequence values
// yang datang SEIRING WAKTU (bukan sekaligus seperti array).
//
// AsyncStream ~ Observable di RxJS / ReadableStream di Web API:
//   - Emit value satu per satu seiring waktu
//   - Consumer pakai `for await value in stream { }` (seperti subscribe)
//   - Bisa cancel (unsubscribe)
//
// USE CASE NYATA:
//   - Harga saham real-time (MIFX)
//   - Chat messages
//   - Live notifications
//   - GPS tracking
//
// PUBLIC API:
//   - WebSocketClient(url:) — buat koneksi
//   - .messages: AsyncStream<String> — stream pesan masuk
//   - .send(message:) — kirim pesan
//   - .disconnect() — tutup koneksi
// ============================================================================

import Foundation

// MARK: - WebSocket State
public enum WebSocketState: Sendable {
    case disconnected
    case connecting
    case connected
    case error(String)
}

// MARK: - WebSocketClient
/// Real-time bidirectional client via URLSessionWebSocketTask.
///
/// ~ Analog: `const ws = new WebSocket('wss://...')`
public final class WebSocketClient: @unchecked Sendable {

    private var webSocketTask: URLSessionWebSocketTask?
    private let session: URLSession
    private let url: URL

    // Continuation untuk streaming messages ke consumer.
    private var continuation: AsyncStream<String>.Continuation?

    // State tracking
    public private(set) var state: WebSocketState = .disconnected

    // =========================================================================
    // Init — buat client dengan URL WebSocket.
    // ~ Analog: const ws = new WebSocket('wss://echo.websocket.org')
    // =========================================================================
    public init(url: URL) {
        self.url = url
        self.session = URLSession(configuration: .default)
    }

    // =========================================================================
    // messages — AsyncStream yang emit setiap pesan masuk.
    //
    // ~ Analog RxJS:
    //   const messages$ = new Observable(subscriber => {
    //     ws.onmessage = (event) => subscriber.next(event.data)
    //     ws.onclose = () => subscriber.complete()
    //   })
    //
    // ~ Analog socket.io:
    //   socket.on('message', (data) => { ... })
    //
    // Consumer pakai:
    //   for await message in client.messages { print(message) }
    // =========================================================================
    public var messages: AsyncStream<String> {
        AsyncStream { continuation in
            self.continuation = continuation
            self.connect()

            // Cleanup saat stream di-cancel (consumer stop listening).
            // ~ Analog: subscription.unsubscribe() / socket.off('message')
            continuation.onTermination = { @Sendable _ in
                self.disconnect()
            }
        }
    }

    // =========================================================================
    // send — kirim pesan ke server.
    // ~ Analog: ws.send('hello') / socket.emit('message', data)
    // =========================================================================
    public func send(message: String) {
        let wsMessage = URLSessionWebSocketTask.Message.string(message)
        webSocketTask?.send(wsMessage) { error in
            if let error {
                print("WebSocket send error: \(error.localizedDescription)")
            }
        }
    }

    // =========================================================================
    // disconnect — tutup koneksi.
    // ~ Analog: ws.close() / socket.disconnect()
    // =========================================================================
    public func disconnect() {
        state = .disconnected
        webSocketTask?.cancel(with: .normalClosure, reason: nil)
        webSocketTask = nil
        continuation?.finish()
        continuation = nil
    }

    // =========================================================================
    // Private: connect + start listening loop
    // =========================================================================
    private func connect() {
        state = .connecting
        webSocketTask = session.webSocketTask(with: url)
        webSocketTask?.resume()
        state = .connected
        listenForMessages()
    }

    // Recursive listen — terus menerus menunggu pesan baru.
    private func listenForMessages() {
        webSocketTask?.receive { [weak self] result in
            guard let self else { return }

            switch result {
            case .success(let message):
                switch message {
                case .string(let text):
                    // Emit ke AsyncStream → consumer terima di `for await`.
                    self.continuation?.yield(text)
                case .data(let data):
                    if let text = String(data: data, encoding: .utf8) {
                        self.continuation?.yield(text)
                    }
                @unknown default:
                    break
                }
                // Listen lagi untuk pesan berikutnya (loop).
                self.listenForMessages()

            case .failure(let error):
                self.state = .error(error.localizedDescription)
                self.continuation?.finish()
            }
        }
    }
}
