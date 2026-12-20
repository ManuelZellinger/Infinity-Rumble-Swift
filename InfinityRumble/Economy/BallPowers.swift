import Foundation

/// Special abilities on balls/skins — first/default has none.
enum BallPowerKey: String, Codable, CaseIterable {
    case none
    case snow          // trail freeze-ish slow on hit zone
    case autofocusPlus // stronger auto-align + brake
    case tiny          // smaller hitbox, harder to hit, less mass feel
    case heavy         // larger, more shove power
    case ghost         // brief opacity after hit
    case magnet        // slight pull toward nearest foe when aiming
    case turbo         // short speed burst on shove/fire
}

struct BallPower: Equatable {
    var key: BallPowerKey
    var value: Double
    var titleDE: String
    var titleEN: String
    var detailDE: String
    var detailEN: String

    func title(_ de: Bool) -> String { de ? titleDE : titleEN }
    func detail(_ de: Bool) -> String { de ? detailDE : detailEN }

    static let none = BallPower(
        key: .none, value: 0,
        titleDE: "Keine Fähigkeit", titleEN: "No ability",
        detailDE: "Gewöhnliche Starter-Kugel", detailEN: "Plain starter ball"
    )
}

enum BallPowerCatalog {
    static func power(forSkinId id: String) -> BallPower {
        switch id {
        case "s_default": return .none
        case "s_rings":
            return BallPower(key: .magnet, value: 0.08, titleDE: "Magnet-Visier", titleEN: "Magnet aim",
                            detailDE: "Leichter Zug zum nächsten Ziel", detailEN: "Slight pull to nearest target")
        case "s_angry":
            return BallPower(key: .turbo, value: 1.15, titleDE: "Wut-Boost", titleEN: "Rage boost",
                            detailDE: "Kurzer Temposchub beim Angriff", detailEN: "Short speed burst on attack")
        case "s_big":
            return BallPower(key: .heavy, value: 1.18, titleDE: "Tank", titleEN: "Tank",
                            detailDE: "Größer · stärkerer Schubs", detailEN: "Bigger · stronger shove")
        case "s_mini":
            return BallPower(key: .tiny, value: 0.88, titleDE: "Mini", titleEN: "Mini",
                            detailDE: "Kleiner · schwerer zu treffen", detailEN: "Smaller · harder to hit")
        case "s_gold":
            return BallPower(key: .autofocusPlus, value: 1.35, titleDE: "Präzisions-Fokus", titleEN: "Precision focus",
                            detailDE: "Deutlich besserer Autofokus", detailEN: "Much stronger autofocus")
        case "ps_phoenix":
            return BallPower(key: .turbo, value: 1.22, titleDE: "Phönix-Flamme", titleEN: "Phoenix flame",
                            detailDE: "Starker Boost + Neon-Trail", detailEN: "Strong boost + neon trail")
        case "ps_glitch":
            return BallPower(key: .ghost, value: 0.6, titleDE: "Glitch", titleEN: "Glitch",
                            detailDE: "Kurz schwer sichtbar nach Treffer", detailEN: "Briefly hard to see after hit")
        case "ps_royal":
            return BallPower(key: .heavy, value: 1.12, titleDE: "Royal Mass", titleEN: "Royal mass",
                            detailDE: "Stabiler auf der Map", detailEN: "More stable on arena")
        case "ps_shadow":
            return BallPower(key: .snow, value: 0.7, titleDE: "Schattenfrost", titleEN: "Shadow frost",
                            detailDE: "Gegner in der Nähe kurz langsamer", detailEN: "Nearby foes briefly slower")
        default:
            return .none
        }
    }
}
