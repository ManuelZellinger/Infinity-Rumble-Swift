import Foundation

enum GameModeID: String, CaseIterable, Codable {
    case box          // schubsen, schrumpfen, fallen
    case block        // schießen, schrumpfen, kein Fall
    case colorFight   // einfärben, feste Map, kein Fall
}

struct GameModeRules {
    let id: GameModeID
    var shrinksArena: Bool {
        switch id {
        case .box, .block: return true
        case .colorFight: return false
        }
    }
    var canFallOff: Bool {
        switch id {
        case .box: return true
        case .block, .colorFight: return false
        }
    }
    var usesBoxingGloves: Bool { id == .box }
    var usesBlaster: Bool { id == .block || id == .colorFight }
    var crownByKnockouts: Bool { id == .box }
    /// Minimum arena scale relative to ball diameter (~1.0 = ball-sized)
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
