import Foundation

struct QuestDef: Identifiable, Codable, Equatable {
    let id: String
    var titleDE: String
    var titleEN: String
    var target: Int
    var coinReward: Int
    var progressKey: String

    func title(_ de: Bool) -> String { de ? titleDE : titleEN }
}

enum QuestFactory {
    /// Infinite pool — generated from templates + seed
    static func dailyPool(seed: Int, count: Int = 6) -> [QuestDef] {
        let templates: [(String, String, String, Int, Int, String)] = [
            ("q_ko", "Schubse %d Gegner runter", "Push %d opponents off", 10, 40, "ko"),
            ("q_win", "Sei %dx Platz 1", "Finish 1st %d times", 3, 60, "win"),
            ("q_team", "Sei %dx Bester im Team", "Be team-best %d times", 5, 50, "teamBest"),
            ("q_shots", "Land %d Treffer", "Land %d hits", 25, 35, "hits"),
            ("q_play", "Spiele %d Matches", "Play %d matches", 5, 30, "matches"),
            ("q_color", "Färbe %d Gegner", "Paint %d foes", 15, 45, "paints"),
            ("q_survive", "Überlebe %d Sekunden gesamt", "Survive %d seconds total", 180, 40, "survive"),
            ("q_crown", "Hole %dx die Krone", "Earn the crown %d times", 2, 55, "crown"),
        ]
        var out: [QuestDef] = []
        for i in 0..<count {
            let t = templates[(seed + i) % templates.count]
            let mult = 1 + ((seed + i) / templates.count) % 3
            let target = t.3 * mult
            let reward = t.4 * mult
            out.append(QuestDef(
                id: "\(t.0)_\(seed)_\(i)",
                titleDE: String(format: t.1, target),
                titleEN: String(format: t.2, target),
                target: target,
                coinReward: reward,
                progressKey: t.5
            ))
        }
        return out
    }
}
