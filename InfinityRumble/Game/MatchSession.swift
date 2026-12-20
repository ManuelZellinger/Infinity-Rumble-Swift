import Foundation

/// Session summary → Farbkübel after match (closer to your reward rules).
struct MatchSession {
    var mode: GameModeID
    var localPlace: Int?           // 1 = best
    var teamRank: Int?             // 1 = winning team
    var originalTeamRank: Int?     // colorFight: rank of starting team
    var knockoutKing: Bool
    var botNames: [String]

    static func startWithBots(mode: GameModeID, totalSlots: Int, humanName: String) -> MatchSession {
        let bots = BotNames.pick(count: max(0, totalSlots - 1), excluding: [humanName])
        return MatchSession(
            mode: mode,
            localPlace: nil,
            teamRank: nil,
            originalTeamRank: nil,
            knockoutKing: false,
            botNames: bots
        )
    }

    func paintDelta() -> Int {
        switch mode {
        case .box:
            return PaintReward.box(lastAlivePlace: localPlace, knockoutKing: knockoutKing)
        case .block:
            if let teamRank { return PaintReward.team(rank: teamRank) }
            if let localPlace { return PaintReward.solo(place: localPlace) }
            return 0
        case .colorFight:
            if let originalTeamRank { return PaintReward.colorFight(originalTeamRank: originalTeamRank) }
            return 0
        }
    }
}
