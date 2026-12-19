import Foundation

#if canImport(GameKit)
import GameKit

// MARK: - Game Center matchmaking scaffold
// Docs: https://developer.apple.com/documentation/gamekit/finding-multiple-players-for-a-game
// Real-time match still needs your authoritative server OR GKMatch data mode.

@MainActor
final class GameKitMatchService: NSObject, ObservableObject {
    @Published var isAuthenticated = false
    @Published var status: String = ""

    func authenticate() {
        GKLocalPlayer.local.authenticateHandler = { [weak self] vc, error in
            if let error {
                self?.status = error.localizedDescription
                return
            }
            self?.isAuthenticated = GKLocalPlayer.local.isAuthenticated
            self?.status = self?.isAuthenticated == true ? "Game Center OK" : "Not signed in"
        }
    }

    /// Automatch 2…maxPlayers (hosted or peer — wire to your mode).
    func findMatch(minPlayers: Int, maxPlayers: Int, completion: @escaping (Result<GKMatch, Error>) -> Void) {
        let request = GKMatchRequest()
        request.minPlayers = minPlayers
        request.maxPlayers = maxPlayers
        GKMatchmaker.shared().findMatch(for: request) { match, error in
            if let error {
                completion(.failure(error))
                return
            }
            if let match {
                completion(.success(match))
            }
        }
    }
}
#else
@MainActor
final class GameKitMatchService: ObservableObject {
    @Published var isAuthenticated = false
    @Published var status: String = "GameKit unavailable"
    func authenticate() {}
    func findMatch(minPlayers: Int, maxPlayers: Int, completion: @escaping (Result<String, Error>) -> Void) {
        completion(.failure(NSError(domain: "GK", code: -1)))
    }
}
#endif
