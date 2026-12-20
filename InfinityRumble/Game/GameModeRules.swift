import Foundation

enum GameModeID: String, CaseIterable, Codable {
    case box
    case block
    case colorFight
}

struct GameModeRules {
    let id: GameModeID
    var shrinksArena: Bool {
        switch id {
        case .box, .block: return true
        case .colorFight: return false
        }
    }
    var canFallOff: Bool { id == .box }
    var usesBoxingGloves: Bool { id == .box }
    var usesDualWeapons: Bool { id == .block }
    var usesBlaster: Bool { id == .block || id == .colorFight }
    var usesBlockCover: Bool { id == .block }
    var crownByKnockouts: Bool { id == .box }
    var minArenaScale: CGFloat { id == .colorFight ? 1.0 : 0.12 }
    var colorFightDuration: TimeInterval { 120 }
}

extension GameModeID {
    var rules: GameModeRules { GameModeRules(id: self) }
    var displayDE: String {
        switch self {
        case .box: return "Box / Schubsen"
        case .block: return "Schießen"
        case .colorFight: return "Farbkampf"
        }
    }
}
