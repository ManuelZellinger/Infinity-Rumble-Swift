import SwiftUI

enum ItemRarity: Int, CaseIterable, Codable, Identifiable {
    case common = 0      // Gewöhnlich — blau
    case rare = 1        // Selten
    case epic = 2        // Episch
    case mythic = 3      // Mythisch
    case legendary = 4   // Legendär — gold

    var id: Int { rawValue }

    func title(_ de: Bool) -> String {
        switch self {
        case .common: return de ? "Gewöhnlich" : "Common"
        case .rare: return de ? "Selten" : "Rare"
        case .epic: return de ? "Episch" : "Epic"
        case .mythic: return de ? "Mythisch" : "Mythic"
        case .legendary: return de ? "Legendär" : "Legendary"
        }
    }

    var badgeColor: Color {
        switch self {
        case .common: return .blue
        case .rare: return .purple
        case .epic: return .pink
        case .mythic: return .red
        case .legendary: return Color(red: 1, green: 0.84, blue: 0.2)
        }
    }

    var background: LinearGradient {
        switch self {
        case .common:
            return LinearGradient(colors: [Color.blue.opacity(0.55), Color.blue.opacity(0.2)], startPoint: .top, endPoint: .bottom)
        case .rare:
            return LinearGradient(colors: [Color.purple.opacity(0.6), Color.indigo.opacity(0.25)], startPoint: .top, endPoint: .bottom)
        case .epic:
            return LinearGradient(colors: [Color.pink.opacity(0.65), Color.purple.opacity(0.3)], startPoint: .top, endPoint: .bottom)
        case .mythic:
            return LinearGradient(colors: [Color.red.opacity(0.7), Color.orange.opacity(0.35)], startPoint: .top, endPoint: .bottom)
        case .legendary:
            return LinearGradient(colors: [Color(red: 1, green: 0.85, blue: 0.2), Color.orange.opacity(0.55)], startPoint: .top, endPoint: .bottom)
        }
    }

    /// Star-drop style: higher taps nudge rarity upward (capped).
    func upgraded(by taps: Int) -> ItemRarity {
        let next = min(ItemRarity.legendary.rawValue, rawValue + max(0, taps - 1) / 1)
        // taps 1 = same, 2 = +chance conceptually handled in loot table; here soft bump
        let bump = min(2, max(0, taps - 1))
        return ItemRarity(rawValue: min(4, rawValue + bump)) ?? self
    }
}
