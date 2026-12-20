import Foundation

enum PaintReward {
    /// Platz 1-based → delta. 1=+5 … 6=0, 7=-1, …
    static func solo(place: Int) -> Int {
        guard place >= 1 else { return 0 }
        return 6 - place
    }

    /// Team rank 1-based → delta for every member of that team
    static func team(rank: Int) -> Int {
        guard rank >= 1 else { return 0 }
        return 6 - rank
    }

    /// Box: last alive +5, knockout king +6, place among survivors/eliminated
    static func box(lastAlivePlace: Int?, knockoutKing: Bool) -> Int {
        var total = 0
        if let p = lastAlivePlace { total += solo(place: p) }
        if knockoutKing { total += 6 }
        return total
    }

    /// Color fight: only original team rank
    static func colorFight(originalTeamRank: Int) -> Int {
        team(rank: originalTeamRank)
    }
}

struct Matchmaking {
    /// Prefer opponents whose buckets are within ±tolerance of local
    static func scoreSimilarity(local: Int, other: Int, tolerance: Int = 8) -> Int {
        let d = abs(local - other)
        if d <= tolerance { return 100 - d }
        return max(0, 50 - d)
    }
}

enum BotNames {
    static let pool = [
        "NeonFox", "CubePunch", "PixelKai", "GlowBear", "VoidNova",
        "TurboMiz", "RumbleX", "ChromeJay", "BlitzOrb", "ShadowPip",
        "AquaDrift", "LaserMoe", "FrostByte", "HyperKit", "ZenSpark"
    ]
    static func pick(count: Int, excluding: Set<String> = []) -> [String] {
        var available = pool.filter { !excluding.contains($0) }.shuffled()
        var out: [String] = []
        for i in 0..<count {
            if available.isEmpty {
                out.append("Bot\(i+1)")
            } else {
                out.append(available.removeFirst())
            }
        }
        return out
    }
}
