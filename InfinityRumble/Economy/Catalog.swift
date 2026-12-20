import Foundation

struct WeaponDef: Identifiable, Codable, Equatable {
    let id: String
    var nameDE: String
    var nameEN: String
    var rarity: ItemRarity
    var range: Double          // 0.6 … 1.8
    var fireRate: Double       // shots / relative
    var damage: Double
    var unlockBuckets: Int     // 0 = start
    var coinPrice: Int

    func title(_ de: Bool) -> String { de ? nameDE : nameEN }
}

struct GloveDef: Identifiable, Codable, Equatable {
    let id: String
    var nameDE: String
    var nameEN: String
    var rarity: ItemRarity
    var side: String           // left / right / both
    var knockback: Double
    var difficulty: Double     // higher = harder timing
    var unlockBuckets: Int
    var coinPrice: Int
    func title(_ de: Bool) -> String { de ? nameDE : nameEN }
}

struct SkinDef: Identifiable, Codable, Equatable {
    let id: String
    var nameDE: String
    var nameEN: String
    var rarity: ItemRarity
    var patternId: Int
    var faceId: Int
    var ballScale: Double      // 0.85 … 1.2
    var unlockBuckets: Int
    var coinPrice: Int
    func title(_ de: Bool) -> String { de ? nameDE : nameEN }
}

struct ShieldDef: Identifiable, Codable, Equatable {
    let id: String
    var nameDE: String
    var nameEN: String
    var rarity: ItemRarity
    var strength: Double
    var cooldown: Double
    var unlockBuckets: Int
    var coinPrice: Int
    func title(_ de: Bool) -> String { de ? nameDE : nameEN }
}

enum Catalog {
    static let weapons: [WeaponDef] = [
        .init(id: "w_pistol", nameDE: "Standard-Pistole", nameEN: "Standard Pistol", rarity: .common, range: 0.7, fireRate: 1.0, damage: 1.0, unlockBuckets: 0, coinPrice: 0),
        .init(id: "w_burst", nameDE: "Burst-Pistole", nameEN: "Burst Pistol", rarity: .common, range: 0.75, fireRate: 1.3, damage: 0.9, unlockBuckets: 10, coinPrice: 80),
        .init(id: "w_smg", nameDE: "Neon-SMG", nameEN: "Neon SMG", rarity: .rare, range: 0.65, fireRate: 1.7, damage: 0.75, unlockBuckets: 20, coinPrice: 200),
        .init(id: "w_carbine", nameDE: "Carbine", nameEN: "Carbine", rarity: .rare, range: 1.0, fireRate: 1.1, damage: 1.15, unlockBuckets: 30, coinPrice: 280),
        .init(id: "w_plasma", nameDE: "Plasma-Rifle", nameEN: "Plasma Rifle", rarity: .epic, range: 1.15, fireRate: 0.95, damage: 1.35, unlockBuckets: 40, coinPrice: 450),
        .init(id: "w_rail", nameDE: "Railgun", nameEN: "Railgun", rarity: .mythic, range: 1.55, fireRate: 0.55, damage: 1.8, unlockBuckets: 60, coinPrice: 700),
        .init(id: "w_sniper", nameDE: "Void-Sniper", nameEN: "Void Sniper", rarity: .legendary, range: 1.8, fireRate: 0.4, damage: 2.2, unlockBuckets: 80, coinPrice: 1200),
        .init(id: "w_shotty", nameDE: "Scatter-Blaster", nameEN: "Scatter Blaster", rarity: .epic, range: 0.55, fireRate: 0.85, damage: 1.6, unlockBuckets: 50, coinPrice: 520),
    ]

    static let gloves: [GloveDef] = [
        .init(id: "g_basic", nameDE: "Standard-Handschuhe", nameEN: "Standard Gloves", rarity: .common, side: "both", knockback: 1.0, difficulty: 0.4, unlockBuckets: 0, coinPrice: 0),
        .init(id: "g_left", nameDE: "Linker Haken", nameEN: "Left Hook", rarity: .rare, side: "left", knockback: 1.25, difficulty: 0.55, unlockBuckets: 15, coinPrice: 160),
        .init(id: "g_right", nameDE: "Rechte Gerade", nameEN: "Right Straight", rarity: .rare, side: "right", knockback: 1.25, difficulty: 0.55, unlockBuckets: 15, coinPrice: 160),
        .init(id: "g_heavy", nameDE: "Titan-Fäuste", nameEN: "Titan Fists", rarity: .epic, side: "both", knockback: 1.55, difficulty: 0.7, unlockBuckets: 35, coinPrice: 400),
        .init(id: "g_swift", nameDE: "Blitz-Pads", nameEN: "Swift Pads", rarity: .mythic, side: "both", knockback: 1.15, difficulty: 0.35, unlockBuckets: 55, coinPrice: 650),
        .init(id: "g_legend", nameDE: "Crown-Crushers", nameEN: "Crown Crushers", rarity: .legendary, side: "both", knockback: 1.85, difficulty: 0.8, unlockBuckets: 90, coinPrice: 1100),
    ]

    static let skins: [SkinDef] = [
        .init(id: "s_default", nameDE: "Klassik", nameEN: "Classic", rarity: .common, patternId: 0, faceId: 0, ballScale: 1.0, unlockBuckets: 0, coinPrice: 0),
        .init(id: "s_rings", nameDE: "Ringe", nameEN: "Rings", rarity: .common, patternId: 1, faceId: 0, ballScale: 1.0, unlockBuckets: 10, coinPrice: 60),
        .init(id: "s_angry", nameDE: "Wut-Visor", nameEN: "Rage Visor", rarity: .rare, patternId: 2, faceId: 1, ballScale: 1.0, unlockBuckets: 25, coinPrice: 180),
        .init(id: "s_big", nameDE: "Tank-Kugel", nameEN: "Tank Ball", rarity: .epic, patternId: 1, faceId: 2, ballScale: 1.18, unlockBuckets: 45, coinPrice: 380),
        .init(id: "s_mini", nameDE: "Mini-Orb", nameEN: "Mini Orb", rarity: .rare, patternId: 0, faceId: 0, ballScale: 0.88, unlockBuckets: 20, coinPrice: 150),
        .init(id: "s_gold", nameDE: "Gold-Shell", nameEN: "Gold Shell", rarity: .legendary, patternId: 3, faceId: 1, ballScale: 1.05, unlockBuckets: 100, coinPrice: 1500),
    ]

    static let shields: [ShieldDef] = [
        .init(id: "sh_none", nameDE: "Kein Schild", nameEN: "No Shield", rarity: .common, strength: 0, cooldown: 0, unlockBuckets: 0, coinPrice: 0),
        .init(id: "sh_light", nameDE: "Leichtschild", nameEN: "Light Shield", rarity: .common, strength: 0.35, cooldown: 4, unlockBuckets: 10, coinPrice: 90),
        .init(id: "sh_pulse", nameDE: "Puls-Schild", nameEN: "Pulse Shield", rarity: .rare, strength: 0.55, cooldown: 5, unlockBuckets: 30, coinPrice: 240),
        .init(id: "sh_fort", nameDE: "Fortress", nameEN: "Fortress", rarity: .epic, strength: 0.8, cooldown: 7, unlockBuckets: 50, coinPrice: 480),
        .init(id: "sh_aegis", nameDE: "Neon-Aegis", nameEN: "Neon Aegis", rarity: .legendary, strength: 1.0, cooldown: 6, unlockBuckets: 85, coinPrice: 1000),
    ]

    static func weapon(_ id: String) -> WeaponDef? { weapons.first { $0.id == id } }
    static func glove(_ id: String) -> GloveDef? { gloves.first { $0.id == id } }
    static func skin(_ id: String) -> SkinDef? { skins.first { $0.id == id } }
    static func shield(_ id: String) -> ShieldDef? { shields.first { $0.id == id } }
}
