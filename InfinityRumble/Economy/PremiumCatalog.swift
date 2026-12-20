import Foundation

/// Real-money / premium cosmetics — stronger effects, flashy ids.
struct PremiumSkin: Identifiable, Equatable {
    let id: String
    var nameDE: String
    var nameEN: String
    var rarity: ItemRarity
    var patternId: Int
    var faceId: Int
    var ballScale: Double
    /// Special power description
    var powerDE: String
    var powerEN: String
    var powerKey: String   // applied in game later
    var powerValue: Double
    var productId: String
    var priceLabel: String

    func title(_ de: Bool) -> String { de ? nameDE : nameEN }
    func power(_ de: Bool) -> String { de ? powerDE : powerEN }
}

struct CoinPack: Identifiable, Equatable {
    let id: String
    var coins: Int
    var productId: String
    var priceLabel: String
    var nameDE: String
    var nameEN: String
    func title(_ de: Bool) -> String { de ? nameDE : nameEN }
}

enum PremiumCatalog {
    static let skins: [PremiumSkin] = [
        .init(id: "ps_phoenix", nameDE: "Phönix-Orb", nameEN: "Phoenix Orb", rarity: .legendary,
              patternId: 4, faceId: 2, ballScale: 1.08,
              powerDE: "+12% Knockback", powerEN: "+12% knockback", powerKey: "knockback", powerValue: 1.12,
              productId: "com.infinityrumble.skin.phoenix", priceLabel: "4,99 €"),
        .init(id: "ps_glitch", nameDE: "Glitch-Core", nameEN: "Glitch Core", rarity: .mythic,
              patternId: 5, faceId: 1, ballScale: 1.0,
              powerDE: "+10% Feuerrate", powerEN: "+10% fire rate", powerKey: "firerate", powerValue: 1.10,
              productId: "com.infinityrumble.skin.glitch", priceLabel: "3,99 €"),
        .init(id: "ps_royal", nameDE: "Royal Chrome", nameEN: "Royal Chrome", rarity: .legendary,
              patternId: 6, faceId: 0, ballScale: 1.05,
              powerDE: "+15% Schild", powerEN: "+15% shield", powerKey: "shield", powerValue: 1.15,
              productId: "com.infinityrumble.skin.royal", priceLabel: "5,99 €"),
        .init(id: "ps_shadow", nameDE: "Shadow Pulse", nameEN: "Shadow Pulse", rarity: .epic,
              patternId: 7, faceId: 2, ballScale: 0.95,
              powerDE: "+8% Tempo", powerEN: "+8% speed", powerKey: "speed", powerValue: 1.08,
              productId: "com.infinityrumble.skin.shadow", priceLabel: "2,99 €"),
    ]

    static let coinPacks: [CoinPack] = [
        .init(id: "c_small", coins: 300, productId: "com.infinityrumble.coins.300", priceLabel: "0,99 €", nameDE: "Münz-Stack", nameEN: "Coin Stack"),
        .init(id: "c_mid", coins: 1200, productId: "com.infinityrumble.coins.1200", priceLabel: "3,99 €", nameDE: "Münz-Truhe", nameEN: "Coin Crate"),
        .init(id: "c_big", coins: 3500, productId: "com.infinityrumble.coins.3500", priceLabel: "9,99 €", nameDE: "Münz-Vault", nameEN: "Coin Vault"),
        .init(id: "c_mega", coins: 9000, productId: "com.infinityrumble.coins.9000", priceLabel: "19,99 €", nameDE: "Mega-Vault", nameEN: "Mega Vault"),
    ]
}
