import Foundation

enum LootKind: String, Codable {
    case coins, weapon, glove, skin, shield
}

struct LootReward: Identifiable {
    let id = UUID()
    var kind: LootKind
    var rarity: ItemRarity
    var amount: Int           // coins or 1 item
    var itemId: String?
    var label: String
}

enum StarDropLogic {
    /// Brawl-Stars-like: each tap can upgrade displayed rarity; open on 4th interaction.
    /// taps: 1…3 preview, 4 reveals final reward.
    static func previewRarity(base: ItemRarity, taps: Int) -> ItemRarity {
        guard taps > 0 else { return base }
        // each extra tap has chance to bump — deterministic soft bump for UI feel
        var r = base.rawValue
        for t in 1...min(3, taps) {
            if (t + base.rawValue) % 3 == 0 { r = min(4, r + 1) }
        }
        return ItemRarity(rawValue: r) ?? base
    }

    static func roll(bucketsMilestone: Int, languageDE: Bool) -> LootReward {
        // Higher milestones → better base rarity weight
        let tier = min(4, bucketsMilestone / 30)
        let roll = Int.random(in: 0...100)
        let rarity: ItemRarity
        switch roll {
        case 0..<45: rarity = ItemRarity(rawValue: min(4, tier)) ?? .common
        case 45..<70: rarity = ItemRarity(rawValue: min(4, tier + 1)) ?? .rare
        case 70..<88: rarity = ItemRarity(rawValue: min(4, tier + 2)) ?? .epic
        case 88..<97: rarity = ItemRarity(rawValue: min(4, max(3, tier + 2))) ?? .mythic
        default: rarity = .legendary
        }

        let kindRoll = Int.random(in: 0...100)
        if kindRoll < 40 {
            let coins = (20 + rarity.rawValue * 40) * (1 + bucketsMilestone / 50)
            return LootReward(kind: .coins, rarity: rarity, amount: coins, itemId: nil,
                             label: languageDE ? "\(coins) Münzen" : "\(coins) coins")
        } else if kindRoll < 60 {
            let pool = Catalog.weapons.filter { $0.rarity.rawValue <= rarity.rawValue && $0.unlockBuckets > 0 }
            let w = pool.randomElement() ?? Catalog.weapons[1]
            return LootReward(kind: .weapon, rarity: w.rarity, amount: 1, itemId: w.id, label: w.title(languageDE))
        } else if kindRoll < 75 {
            let pool = Catalog.gloves.filter { $0.rarity.rawValue <= rarity.rawValue }
            let g = pool.randomElement() ?? Catalog.gloves[0]
            return LootReward(kind: .glove, rarity: g.rarity, amount: 1, itemId: g.id, label: g.title(languageDE))
        } else if kindRoll < 90 {
            let pool = Catalog.skins.filter { $0.rarity.rawValue <= rarity.rawValue }
            let s = pool.randomElement() ?? Catalog.skins[0]
            return LootReward(kind: .skin, rarity: s.rarity, amount: 1, itemId: s.id, label: s.title(languageDE))
        } else {
            let pool = Catalog.shields.filter { $0.rarity.rawValue <= rarity.rawValue && $0.id != "sh_none" }
            let s = pool.randomElement() ?? Catalog.shields[1]
            return LootReward(kind: .shield, rarity: s.rarity, amount: 1, itemId: s.id, label: s.title(languageDE))
        }
    }

    /// Every 10 paint buckets → one chest charge
    static func chestsEarned(totalBuckets: Int, claimedChests: Int) -> Int {
        max(0, totalBuckets / 10 - claimedChests)
    }
}
