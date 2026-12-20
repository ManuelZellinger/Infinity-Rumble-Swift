import Foundation

struct SeasonInfo: Equatable {
    var id: String
    var nameDE: String
    var nameEN: String
    var number: Int
    func title(_ de: Bool) -> String { de ? nameDE : nameEN }

    static var current: SeasonInfo {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month], from: Date())
        let y = comps.year ?? 2026
        let m = comps.month ?? 1
        let names = ["", "Frost", "Neon", "Plasma", "Void", "Solar", "Chrome", "Pulse", "Orbit", "Nova", "Quantum", "Aether", "Rumble"]
        return SeasonInfo(id: "s\(y)_\(m)", nameDE: "Saison \(names[m])", nameEN: "\(names[m]) Season", number: (y - 2026) * 12 + m)
    }
}

/// Pass: solid value, not broken — 1.5× not 3×.
enum IRPass {
    static let productId = "com.infinityrumble.pass.season"
    static let priceLabel = "6,99 €"
    static let coinMultiplier = 1
    /// +50% coins from quests
    static let coinBonusPercent = 50
    static let tokenMultiplier = 1
    /// +50% tokens
    static let tokenBonusPercent = 50
    static let canSkipQuests = true
    /// Extra: one free Star Drop claim simulation per day handled in AppState if needed
}

struct TokenTrackReward: Identifiable, Equatable {
    let id: String
    var cost: Int
    var kind: LootKind
    var itemId: String
    var rarity: ItemRarity
    var labelDE: String
    var labelEN: String
    func label(_ de: Bool) -> String { de ? labelDE : labelEN }
}

enum TokenTrack {
    static let milestoneCosts: [Int] = [40, 80, 120, 180, 240, 320, 400, 500, 620, 750]

    static func nextCost(unlockedCount: Int) -> Int {
        if unlockedCount < milestoneCosts.count { return milestoneCosts[unlockedCount] }
        return 500 + (unlockedCount - milestoneCosts.count + 1) * 120
    }

    static func choices(owned: Set<String>, unlockedCount: Int, de: Bool) -> [TokenTrackReward] {
        let maxRarity = min(4, unlockedCount / 3)
        var pool: [TokenTrackReward] = []
        for w in Catalog.weapons where !owned.contains(w.id) && w.rarity.rawValue <= maxRarity {
            pool.append(TokenTrackReward(id: "tw_\(w.id)", cost: 0, kind: .weapon, itemId: w.id, rarity: w.rarity, labelDE: w.nameDE, labelEN: w.nameEN))
        }
        for g in Catalog.gloves where !owned.contains(g.id) && g.rarity.rawValue <= maxRarity {
            pool.append(TokenTrackReward(id: "tg_\(g.id)", cost: 0, kind: .glove, itemId: g.id, rarity: g.rarity, labelDE: g.nameDE, labelEN: g.nameEN))
        }
        for s in Catalog.skins where !owned.contains(s.id) && s.rarity.rawValue <= maxRarity {
            pool.append(TokenTrackReward(id: "ts_\(s.id)", cost: 0, kind: .skin, itemId: s.id, rarity: s.rarity, labelDE: s.nameDE, labelEN: s.nameEN))
        }
        for s in Catalog.shields where !owned.contains(s.id) && s.id != "sh_none" && s.rarity.rawValue <= maxRarity {
            pool.append(TokenTrackReward(id: "th_\(s.id)", cost: 0, kind: .shield, itemId: s.id, rarity: s.rarity, labelDE: s.nameDE, labelEN: s.nameEN))
        }
        if pool.isEmpty {
            return [TokenTrackReward(id: "coins_fb", cost: 0, kind: .coins, itemId: "", rarity: .common, labelDE: "80 Münzen", labelEN: "80 coins")]
        }
        return Array(pool.shuffled().prefix(3))
    }
}
