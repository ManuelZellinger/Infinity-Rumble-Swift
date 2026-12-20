import Foundation

struct PremiumSkin: Identifiable, Equatable {
    let id: String
    var nameDE: String
    var nameEN: String
    var rarity: ItemRarity
    var patternId: Int
    var faceId: Int
    var ballScale: Double
    var powerDE: String
    var powerEN: String
    var powerKey: String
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
    var bonusPercent: Int
    func title(_ de: Bool) -> String { de ? nameDE : nameEN }
}

struct DealOffer: Identifiable, Equatable {
    let id: String
    var titleDE: String
    var titleEN: String
    var detailDE: String
    var detailEN: String
    var priceLabel: String
    var productId: String
    var coinGrant: Int
    var tokenGrant: Int
    func title(_ de: Bool) -> String { de ? titleDE : titleEN }
    func detail(_ de: Bool) -> String { de ? detailDE : detailEN }
}

enum PremiumCatalog {
    /// Fair IAP: stronger than free, not pay-to-win extremes.
    static let skins: [PremiumSkin] = [
        .init(id: "ps_shadow", nameDE: "Shadow Pulse", nameEN: "Shadow Pulse", rarity: .epic,
              patternId: 7, faceId: 2, ballScale: 0.95,
              powerDE: "+8% Tempo", powerEN: "+8% speed", powerKey: "speed", powerValue: 1.08,
              productId: "com.infinityrumble.skin.shadow", priceLabel: "1,99 €"),
        .init(id: "ps_glitch", nameDE: "Glitch-Core", nameEN: "Glitch Core", rarity: .mythic,
              patternId: 5, faceId: 1, ballScale: 1.0,
              powerDE: "+10% Feuerrate", powerEN: "+10% fire rate", powerKey: "firerate", powerValue: 1.10,
              productId: "com.infinityrumble.skin.glitch", priceLabel: "2,99 €"),
        .init(id: "ps_phoenix", nameDE: "Phönix-Orb", nameEN: "Phoenix Orb", rarity: .legendary,
              patternId: 4, faceId: 2, ballScale: 1.08,
              powerDE: "+12% Knockback", powerEN: "+12% knockback", powerKey: "knockback", powerValue: 1.12,
              productId: "com.infinityrumble.skin.phoenix", priceLabel: "3,99 €"),
        .init(id: "ps_royal", nameDE: "Royal Chrome", nameEN: "Royal Chrome", rarity: .legendary,
              patternId: 6, faceId: 0, ballScale: 1.05,
              powerDE: "+12% Schild", powerEN: "+12% shield", powerKey: "shield", powerValue: 1.12,
              productId: "com.infinityrumble.skin.royal", priceLabel: "3,99 €"),
        .init(id: "ps_liquid", nameDE: "Liquid Prism", nameEN: "Liquid Prism", rarity: .legendary,
              patternId: 8, faceId: 1, ballScale: 1.02,
              powerDE: "Bessere Spiegelung + leichter Autofokus", powerEN: "Better reflection + slight autofocus",
              powerKey: "autofocus", powerValue: 1.1,
              productId: "com.infinityrumble.skin.liquid", priceLabel: "4,49 €"),
    ]

    /// Coin packs — value scales, bigger packs slightly better €/coin.
    static let coinPacks: [CoinPack] = [
        .init(id: "c_small", coins: 250, productId: "com.infinityrumble.coins.250", priceLabel: "0,99 €", nameDE: "Münz-Stack", nameEN: "Coin Stack", bonusPercent: 0),
        .init(id: "c_mid", coins: 900, productId: "com.infinityrumble.coins.900", priceLabel: "2,99 €", nameDE: "Münz-Truhe", nameEN: "Coin Crate", bonusPercent: 10),
        .init(id: "c_big", coins: 2200, productId: "com.infinityrumble.coins.2200", priceLabel: "5,99 €", nameDE: "Münz-Vault", nameEN: "Coin Vault", bonusPercent: 18),
        .init(id: "c_mega", coins: 5000, productId: "com.infinityrumble.coins.5000", priceLabel: "11,99 €", nameDE: "Mega-Vault", nameEN: "Mega Vault", bonusPercent: 25),
    ]

    /// Rotating deals — seed by day-of-year so offers change regularly.
    static func dealsToday() -> [DealOffer] {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let pool: [DealOffer] = [
            .init(id: "d_starter", titleDE: "Starter-Boost", titleEN: "Starter Boost",
                  detailDE: "400 Münzen + 30 Tokens", detailEN: "400 coins + 30 tokens",
                  priceLabel: "1,49 €", productId: "com.infinityrumble.deal.starter", coinGrant: 400, tokenGrant: 30),
            .init(id: "d_weekend", titleDE: "Wochenend-Pack", titleEN: "Weekend Pack",
                  detailDE: "900 Münzen + 60 Tokens", detailEN: "900 coins + 60 tokens",
                  priceLabel: "2,99 €", productId: "com.infinityrumble.deal.weekend", coinGrant: 900, tokenGrant: 60),
            .init(id: "d_neon", titleDE: "Neon-Deal", titleEN: "Neon Deal",
                  detailDE: "1500 Münzen + 100 Tokens", detailEN: "1500 coins + 100 tokens",
                  priceLabel: "4,49 €", productId: "com.infinityrumble.deal.neon", coinGrant: 1500, tokenGrant: 100),
            .init(id: "d_flash", titleDE: "Flash Offer", titleEN: "Flash Offer",
                  detailDE: "600 Münzen", detailEN: "600 coins",
                  priceLabel: "1,99 €", productId: "com.infinityrumble.deal.flash", coinGrant: 600, tokenGrant: 0),
        ]
        // 2 rotating deals per day
        let a = pool[day % pool.count]
        let b = pool[(day + 2) % pool.count]
        return a.id == b.id ? [a] : [a, b]
    }
}
