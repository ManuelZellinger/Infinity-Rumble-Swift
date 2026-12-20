import Foundation

/// Facial mimik / emotes — on top of skin; default is neutral blink.
struct EmoteDef: Identifiable, Codable, Equatable {
    let id: String
    var nameDE: String
    var nameEN: String
    var rarity: ItemRarity
    /// SF Symbol or procedural key
    var style: String
    var trigger: String   // idle, eliminate, hit, win, fall
    var tokenPrice: Int   // 0 = free/start
    var productId: String? // real-money optional
    var priceLabel: String?

    func title(_ de: Bool) -> String { de ? nameDE : nameEN }
}

enum EmoteCatalog {
    static let all: [EmoteDef] = [
        .init(id: "e_neutral", nameDE: "Neutral", nameEN: "Neutral", rarity: .common,
              style: "neutral", trigger: "idle", tokenPrice: 0, productId: nil, priceLabel: nil),
        .init(id: "e_blink", nameDE: "Zwinkern", nameEN: "Wink", rarity: .common,
              style: "blink", trigger: "idle", tokenPrice: 40, productId: nil, priceLabel: nil),
        .init(id: "e_grin", nameDE: "Grinsen", nameEN: "Grin", rarity: .rare,
              style: "grin", trigger: "hit", tokenPrice: 90, productId: nil, priceLabel: nil),
        .init(id: "e_tongue", nameDE: "Zunge raus", nameEN: "Tongue out", rarity: .epic,
              style: "tongue", trigger: "eliminate", tokenPrice: 180, productId: nil, priceLabel: nil),
        .init(id: "e_rage", nameDE: "Rage", nameEN: "Rage", rarity: .mythic,
              style: "rage", trigger: "hit", tokenPrice: 260, productId: nil, priceLabel: nil),
        .init(id: "e_crown", nameDE: "Königslächeln", nameEN: "Royal smile", rarity: .legendary,
              style: "royal", trigger: "win", tokenPrice: 400, productId: "com.infinityrumble.emote.royal", priceLabel: "1,99 €"),
        .init(id: "e_shock", nameDE: "Schock", nameEN: "Shock", rarity: .rare,
              style: "shock", trigger: "fall", tokenPrice: 120, productId: nil, priceLabel: nil),
    ]

    static func emote(_ id: String) -> EmoteDef? { all.first { $0.id == id } }
}
