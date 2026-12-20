import Foundation

enum LootKind: String, Codable {
    case coins, weapon, glove, skin, shield
}

struct LootReward: Identifiable, Equatable {
    let id: UUID
    var kind: LootKind
    var rarity: ItemRarity
    var amount: Int
    var itemId: String?
    var label: String

    init(kind: LootKind, rarity: ItemRarity, amount: Int, itemId: String?, label: String) {
        self.id = UUID()
        self.kind = kind
        self.rarity = rarity
        self.amount = amount
        self.itemId = itemId
        self.label = label
    }
}

enum ChestType: String {
    case star   // every 10 buckets, Star-Drop style
    case big    // every 100 buckets, 1…20 items
}

enum StarDropLogic {
    /// Weighted rarity. Legendary chest-luck → much higher odds for good items.
    static func rollRarity(luck: ItemRarity = .common) -> ItemRarity {
        // Base weights common→legendary
        var w = [50, 28, 14, 6, 2] // sum 100
        // Shift weight toward higher tiers based on luck
        let shift = luck.rawValue
        for i in 0..<w.count {
            if i >= shift {
                w[i] += 4 * shift
            } else {
                w[i] = max(2, w[i] - 3 * shift)
            }
        }
        let total = w.reduce(0, +)
        var r = Int.random(in: 0..<total)
        for (i, wi) in w.enumerated() {
            r -= wi
            if r < 0 { return ItemRarity(rawValue: i) ?? .common }
        }
        return .common
    }

    static func previewRarity(taps: Int) -> ItemRarity {
        // UI only: each tap can visually upgrade (Brawl Stars feel)
        let bumps = min(3, max(0, taps))
        return ItemRarity(rawValue: min(4, bumps)) ?? .common
    }

    static func rollItem(rarity: ItemRarity, languageDE: Bool) -> LootReward {
        let kindRoll = Int.random(in: 0...100)
        if kindRoll < 38 {
            let coins = 15 + rarity.rawValue * 35 + Int.random(in: 0...20)
            return LootReward(kind: .coins, rarity: rarity, amount: coins, itemId: nil,
                             label: languageDE ? "\(coins) Münzen" : "\(coins) coins")
        } else if kindRoll < 58 {
            let pool = Catalog.weapons.filter { $0.rarity.rawValue <= rarity.rawValue }
            let w = pool.randomElement() ?? Catalog.weapons[0]
            return LootReward(kind: .weapon, rarity: w.rarity, amount: 1, itemId: w.id, label: w.title(languageDE))
        } else if kindRoll < 73 {
            let pool = Catalog.gloves.filter { $0.rarity.rawValue <= rarity.rawValue }
            let g = pool.randomElement() ?? Catalog.gloves[0]
            return LootReward(kind: .glove, rarity: g.rarity, amount: 1, itemId: g.id, label: g.title(languageDE))
        } else if kindRoll < 88 {
            let pool = Catalog.skins.filter { $0.rarity.rawValue <= rarity.rawValue }
            let s = pool.randomElement() ?? Catalog.skins[0]
            return LootReward(kind: .skin, rarity: s.rarity, amount: 1, itemId: s.id, label: s.title(languageDE))
        } else {
            let pool = Catalog.shields.filter { $0.rarity.rawValue <= rarity.rawValue }
            let s = pool.randomElement() ?? Catalog.shields[0]
            return LootReward(kind: .shield, rarity: s.rarity, amount: 1, itemId: s.id, label: s.title(languageDE))
        }
    }

    /// Star Drop: single item, luck from optional chest rarity bias
    static func openStar(languageDE: Bool, luck: ItemRarity = .common) -> LootReward {
        let rarity = rollRarity(luck: luck)
        return rollItem(rarity: rarity, languageDE: languageDE)
    }

    /// Big Box: 1…20 items. Count independent of rarity; rarity only changes quality odds.
    static func openBig(languageDE: Bool, luck: ItemRarity = .common) -> [LootReward] {
        let count = Int.random(in: 1...20)
        return (0..<count).map { _ in
            let rarity = rollRarity(luck: luck)
            return rollItem(rarity: rarity, languageDE: languageDE)
        }
    }

    static func starChestsAvailable(buckets: Int, claimed: Int) -> Int {
        max(0, buckets / 10 - claimed)
    }

    static func bigChestsAvailable(buckets: Int, claimed: Int) -> Int {
        max(0, buckets / 100 - claimed)
    }
}
