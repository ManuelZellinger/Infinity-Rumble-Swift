import Foundation

struct PlayerMatchStats: Identifiable {
    let id: String
    var name: String
    var isBot: Bool
    var place: Int
    var knockouts: Int
    var alive: Bool
    var paintDelta: Int
    var team: Int?
    var colorHex: String
}

struct MatchResults {
    var mode: GameModeID
    var entries: [PlayerMatchStats]
    var durationSeconds: Int

    var sorted: [PlayerMatchStats] {
        entries.sorted { $0.place < $1.place }
    }
}
