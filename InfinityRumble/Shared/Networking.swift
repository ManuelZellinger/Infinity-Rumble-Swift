import Foundation

/// WebSocket client for cross-play with Android.
@MainActor
final class RumbleSocket: NSObject, ObservableObject, URLSessionWebSocketDelegate {
    @Published var connected = false
    @Published var lastError: String?
    @Published var rosterNote: String = ""

    private var task: URLSessionWebSocketTask?
    private var session: URLSession?
    private var seq = 0
    var onEnvelope: ((CPEnvelope) -> Void)?

    func connect(urlString: String) {
        disconnect()
        guard let url = URL(string: urlString), url.scheme?.hasPrefix("ws") == true else {
            lastError = "Invalid WebSocket URL"
            return
        }
        let s = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
        session = s
        let t = s.webSocketTask(with: url)
        task = t
        t.resume()
        receiveLoop()
    }

    func disconnect() {
        task?.cancel(with: .goingAway, reason: nil)
        task = nil
        connected = false
    }

    func send(_ data: Data) {
        task?.send(.data(data)) { [weak self] err in
            if let err {
                Task { @MainActor in self?.lastError = err.localizedDescription }
            }
        }
        // also try text
        if let text = String(data: data, encoding: .utf8) {
            task?.send(.string(text)) { _ in }
        }
    }

    func sendHello(playerId: String, name: String, buckets: Int) {
        if let d = CrossPlayCodec.hello(playerId: playerId, name: name, buckets: buckets) {
            send(d)
        }
    }

    func sendJoin(mode: String, lobby: String, teamCount: Int, perTeam: Int, room: String? = nil) {
        if let d = CrossPlayCodec.join(mode: mode, lobby: lobby, teamCount: teamCount, perTeam: perTeam, room: room) {
            send(d)
        }
    }

    func sendInput(turn: Double, throttle: Double, action: String) {
        seq += 1
        if let d = CrossPlayCodec.input(turn: turn, throttle: throttle, action: action, seq: seq) {
            send(d)
        }
    }

    private func receiveLoop() {
        task?.receive { [weak self] result in
            guard let self else { return }
            switch result {
            case .failure(let err):
                Task { @MainActor in
                    self.connected = false
                    self.lastError = err.localizedDescription
                }
            case .success(let message):
                let data: Data?
                switch message {
                case .data(let d): data = d
                case .string(let s): data = s.data(using: .utf8)
                @unknown default: data = nil
                }
                if let data, let env = CrossPlayCodec.decode(data) {
                    Task { @MainActor in
                        self.onEnvelope?(env)
                        if env.type == "roster" {
                            self.rosterNote = "Cross-Play Lobby"
                        }
                    }
                }
                self.receiveLoop()
            }
        }
    }

    nonisolated func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didOpenWithProtocol protocol: String?) {
        Task { @MainActor in self.connected = true }
    }
}
