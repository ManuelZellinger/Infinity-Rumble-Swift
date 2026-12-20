import Foundation

struct WeaponDef: Identifiable, Codable, Equatable {
    let id: String
    var nameDE: String
    var nameEN: String
    var rarity: ItemRarity
    var range: Double
    var fireRate: Double
    var damage: Double
    var unlockBuckets: Int
    var coinPrice: Int
    func title(_ de: Bool) -> String { de ? nameDE : nameEN }
}

struct GloveDef: Identifiable, Codable, Equatable {
    let id: String
    var nameDE: String
    var nameEN: String
    var rarity: ItemRarity
    var side: String
    var knockback: Double
    var difficulty: Double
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
    var ballScale: Double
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
    /// Balanced: unlock by buckets + fair coin prices (not free-swamp, not whale-only).
    static let weapons: [WeaponDef] = [
        .init(id: "w_pistol", nameDE: "Standard-Pistole", nameEN: "Standard Pistol", rarity: .common, range: 0.7, fireRate: 1.0, damage: 1.0, unlockBuckets: 0, coinPrice: 0),
        .init(id: "w_burst", nameDE: "Burst-Pistole", nameEN: "Burst Pistol", rarity: .common, range: 0.75, fireRate: 1.25, damage: 0.95, unlockBuckets: 8, coinPrice: 60),
        .init(id: "w_smg", nameDE: "Neon-SMG", nameEN: "Neon SMG", rarity: .rare, range: 0.65, fireRate: 1.65, damage: 0.8, unlockBuckets: 18, coinPrice: 140),
        .init(id: "w_carbine", nameDE: "Carbine", nameEN: "Carbine", rarity: .rare, range: 1.0, fireRate: 1.1, damage: 1.15, unlockBuckets: 28, coinPrice: 200),
        .init(id: "w_scatter", nameDE: "Scatter-Blaster", nameEN: "Scatter Blaster", rarity: .epic, range: 0.55, fireRate: 0.9, damage: 1.55, unlockBuckets: 40, coinPrice: 320),
        .init(id: "w_plasma", nameDE: "Plasma-Rifle", nameEN: "Plasma Rifle", rarity: .epic, range: 1.15, fireRate: 0.95, damage: 1.35, unlockBuckets: 48, coinPrice: 380),
        .init(id: "w_rail", nameDE: "Railgun", nameEN: "Railgun", rarity: .mythic, range: 1.55, fireRate: 0.55, damage: 1.8, unlockBuckets: 70, coinPrice: 520),
        .init(id: "w_sniper", nameDE: "Void-Sniper", nameEN: "Void Sniper", rarity: .legendary, range: 1.8, fireRate: 0.4, damage: 2.15, unlockBuckets: 95, coinPrice: 750),
        .init(id: "w_pulse", nameDE: "Pulse-ARC", nameEN: "Pulse ARC", rarity: .mythic, range: 1.2, fireRate: 0.85, damage: 1.5, unlockBuckets: 80, coinPrice: 580),
    ]

    static let gloves: [GloveDef] = [
        .init(id: "g_basic", nameDE: "Standard-Handschuhe", nameEN: "Standard Gloves", rarity: .common, side: "both", knockback: 1.0, difficulty: 0.4, unlockBuckets: 0, coinPrice: 0),
        .init(id: "g_left", nameDE: "Linker Haken", nameEN: "Left Hook", rarity: .rare, side: "left", knockback: 1.22, difficulty: 0.55, unlockBuckets: 12, coinPrice: 110),
        .init(id: "g_right", nameDE: "Rechte Gerade", nameEN: "Right Straight", rarity: .rare, side: "right", knockback: 1.22, difficulty: 0.55, unlockBuckets: 12, coinPrice: 110),
        .init(id: "g_heavy", nameDE: "Titan-Fäuste", nameEN: "Titan Fists", rarity: .epic, side: "both", knockback: 1.5, difficulty: 0.7, unlockBuckets: 32, coinPrice: 280),
        .init(id: "g_swift", nameDE: "Blitz-Pads", nameEN: "Swift Pads", rarity: .mythic, side: "both", knockback: 1.12, difficulty: 0.35, unlockBuckets: 55, coinPrice: 420),
        .init(id: "g_legend", nameDE: "Crown-Crushers", nameEN: "Crown Crushers", rarity: .legendary, side: "both", knockback: 1.8, difficulty: 0.78, unlockBuckets: 90, coinPrice: 680),
        .init(id: "g_dual", nameDE: "Twin-Jab", nameEN: "Twin Jab", rarity: .epic, side: "both", knockback: 1.28, difficulty: 0.5, unlockBuckets: 38, coinPrice: 300),
    ]

    static let skins: [SkinDef] = [
        .init(id: "s_default", nameDE: "Klassik", nameEN: "Classic", rarity: .common, patternId: 0, faceId: 0, ballScale: 1.0, unlockBuckets: 0, coinPrice: 0),
        .init(id: "s_rings", nameDE: "Ringe", nameEN: "Rings", rarity: .common, patternId: 1, faceId: 0, ballScale: 1.0, unlockBuckets: 8, coinPrice: 50),
        .init(id: "s_grid", nameDE: "Grid-Shell", nameEN: "Grid Shell", rarity: .common, patternId: 2, faceId: 0, ballScale: 1.0, unlockBuckets: 14, coinPrice: 70),
        .init(id: "s_mini", nameDE: "Mini-Orb", nameEN: "Mini Orb", rarity: .rare, patternId: 0, faceId: 0, ballScale: 0.88, unlockBuckets: 20, coinPrice: 120),
        .init(id: "s_angry", nameDE: "Wut-Visor", nameEN: "Rage Visor", rarity: .rare, patternId: 2, faceId: 1, ballScale: 1.0, unlockBuckets: 24, coinPrice: 140),
        .init(id: "s_big", nameDE: "Tank-Kugel", nameEN: "Tank Ball", rarity: .epic, patternId: 1, faceId: 2, ballScale: 1.18, unlockBuckets: 42, coinPrice: 280),
        .init(id: "s_ice", nameDE: "Frost-Orb", nameEN: "Frost Orb", rarity: .epic, patternId: 3, faceId: 0, ballScale: 1.0, unlockBuckets: 50, coinPrice: 320),
        .init(id: "s_gold", nameDE: "Gold-Shell", nameEN: "Gold Shell", rarity: .legendary, patternId: 3, faceId: 1, ballScale: 1.05, unlockBuckets: 100, coinPrice: 650),
    ]

    static let shields: [ShieldDef] = [
        .init(id: "sh_none", nameDE: "Kein Schild", nameEN: "No Shield", rarity: .common, strength: 0, cooldown: 0, unlockBuckets: 0, coinPrice: 0),
        .init(id: "sh_light", nameDE: "Leichtschild", nameEN: "Light Shield", rarity: .common, strength: 0.35, cooldown: 4, unlockBuckets: 10, coinPrice: 70),
        .init(id: "sh_pulse", nameDE: "Puls-Schild", nameEN: "Pulse Shield", rarity: .rare, strength: 0.55, cooldown: 5, unlockBuckets: 28, coinPrice: 180),
        .init(id: "sh_fort", nameDE: "Fortress", nameEN: "Fortress", rarity: .epic, strength: 0.8, cooldown: 7, unlockBuckets: 48, coinPrice: 340),
        .init(id: "sh_aegis", nameDE: "Neon-Aegis", nameEN: "Neon Aegis", rarity: .legendary, strength: 1.0, cooldown: 6, unlockBuckets: 85, coinPrice: 600),
    ]

    static func weapon(_ id: String) -> WeaponDef? { weapons.first { $0.id == id } }
    static func glove(_ id: String) -> GloveDef? { gloves.first { $0.id == id } }
    static func skin(_ id: String) -> SkinDef? { skins.first { $0.id == id } }
    static func shield(_ id: String) -> ShieldDef? { shields.first { $0.id == id } }
}
