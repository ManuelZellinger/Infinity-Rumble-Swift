import Foundation

enum GameModeID: String, CaseIterable, Codable {
    case box, block, colorFight

    var rules: GameModeRules {
        switch self {
        case .box:
            return GameModeRules(
                shrinks: true, canFall: true,
                usesBoxingGloves: true, usesDualWeapons: false,
                usesBlaster: false, usesBlockCover: false, fixedTimer: nil
            )
        case .block:
            return GameModeRules(
                shrinks: true, canFall: false,
                usesBoxingGloves: false, usesDualWeapons: true,
                usesBlaster: true, usesBlockCover: true, fixedTimer: nil
            )
        case .colorFight:
            return GameModeRules(
                shrinks: false, canFall: false,
                usesBoxingGloves: false, usesDualWeapons: true,
                usesBlaster: true, usesBlockCover: false, fixedTimer: 120
            )
        }
    }
}

struct GameModeRules {
    var shrinks: Bool
    var canFall: Bool
    var usesBoxingGloves: Bool
    var usesDualWeapons: Bool
    var usesBlaster: Bool
    var usesBlockCover: Bool
    var fixedTimer: Int?
}
