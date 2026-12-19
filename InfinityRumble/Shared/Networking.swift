import Foundation

/// Server-authoritative multiplayer via URLSessionWebSocketTask.
@MainActor
final class GameSocket: ObservableObject {
    @Published var connected = false
    @Published var lastMessage: String?

    private var task: URLSessionWebSocketTask?
    private let session = URLSession(configuration: .default)

    func connect(urlString: String) {
        guard let url = URL(string: urlString) else { return }
        task?.cancel(with: .goingAway, reason: nil)
        let t = session.webSocketTask(with: url)
        task = t
        t.resume()
        connected = true
        receiveLoop()
    }

    func disconnect() {
        task?.cancel(with: .goingAway, reason: nil)
        task = nil
        connected = false
    }

    func sendJSON(_ dict: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: dict),
              let text = String(data: data, encoding: .utf8) else { return }
        task?.send(.string(text)) { _ in }
    }

    private func receiveLoop() {
        task?.receive { [weak self] result in
            Task { @MainActor in
                switch result {
                case .success(let message):
                    switch message {
                    case .string(let s): self?.lastMessage = s
                    case .data(let d): self?.lastMessage = String(data: d, encoding: .utf8)
                    @unknown default: break
                    }
                    self?.receiveLoop()
                case .failure:
                    self?.connected = false
                }
            }
        }
    }
}
