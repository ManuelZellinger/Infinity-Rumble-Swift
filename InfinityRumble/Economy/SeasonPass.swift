import Foundation

struct SeasonInfo: Equatable {
    var id: String
    var nameDE: String
    var nameEN: String
    var number: Int

    func title(_ de: Bool) -> String { de ? nameDE : nameEN }

    /// Rotating season id by calendar month
    static var current: SeasonInfo {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month], from: Date())
        let y = comps.year ?? 2026
        let m = comps.month ?? 1
        let namesDE = ["", "Frost", "Neon", "Plasma", "Void", "Solar", "Chrome", "Pulse", "Orbit", "Nova", "Quantum", "Aether", "Rumble"]
        let namesEN = ["", "Frost", "Neon", "Plasma", "Void", "Solar", "Chrome", "Pulse", "Orbit", "Nova", "Quantum", "Aether", "Rumble"]
        return SeasonInfo(
            id: "s\(y)_\(m)",
            nameDE: "Saison \(namesDE[m])",
            nameEN: "\(namesEN[m]) Season",
            number: (y - 2026) * 12 + m
        )
    }
}

/// Infinity Rumble Pass — 9,99 € (StoreKit product id placeholder).
enum IRPass {
    static let productId = "com.infinityrumble.pass.season"
    static let priceLabel = "9,99 €"
    static let coinMultiplier = 2
    static let tokenMultiplier = 2
    static let canSkipQuests = true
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
    /// Milestone costs (Brawl-like progression)
    static let milestoneCosts: [Int] = [50, 100, 150, 200, 250, 300, 400, 500, 650, 800]

    static func nextCost(unlockedCount: Int) -> Int {
        if unlockedCount < milestoneCosts.count {
            return milestoneCosts[unlockedCount]
        }
        return 500 + (unlockedCount - milestoneCosts.count + 1) * 150
    }

    /// Always 3 options the player does not own yet; early = more common.
    static func choices(owned: Set<String>, unlockedCount: Int, de: Bool) -> [TokenTrackReward] {
        let maxRarity = min(4, unlockedCount / 3) // early mostly common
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
        // Premium skins as token targets later
        for p in PremiumCatalog.skins where !owned.contains(p.id) && unlockedCount >= 4 {
            pool.append(TokenTrackReward(id: "tp_\(p.id)", cost: 0, kind: .skin, itemId: p.id, rarity: p.rarity, labelDE: p.nameDE, labelEN: p.nameEN))
        }

        if pool.isEmpty {
            return [
                TokenTrackReward(id: "coins_fallback", cost: 0, kind: .coins, itemId: "", rarity: .common, labelDE: "80 Münzen", labelEN: "80 coins")
            ]
        }
        return Array(pool.shuffled().prefix(3))
    }
}
