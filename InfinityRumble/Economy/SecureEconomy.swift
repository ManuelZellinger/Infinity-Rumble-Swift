import Foundation
import CryptoKit

/// Local integrity helpers — real anti-cheat needs server authority (Cross-Play).
enum SecureEconomy {
    private static let salt = "IR.v1.economy.salt"

    static func fingerprint(playerId: String, coins: Int, buckets: Int, claimedChests: Int, claimedBig: Int) -> String {
        let raw = "\(playerId)|\(coins)|\(buckets)|\(claimedChests)|\(claimedBig)|\(salt)"
        let digest = SHA256.hash(data: Data(raw.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    static func storeSeal(playerId: String, coins: Int, buckets: Int, claimedChests: Int, claimedBig: Int) {
        let fp = fingerprint(playerId: playerId, coins: coins, buckets: buckets, claimedChests: claimedChests, claimedBig: claimedBig)
        UserDefaults.standard.set(fp, forKey: "ecoSeal")
    }

    static func verifySeal(playerId: String, coins: Int, buckets: Int, claimedChests: Int, claimedBig: Int) -> Bool {
        guard let stored = UserDefaults.standard.string(forKey: "ecoSeal") else { return true }
        return stored == fingerprint(playerId: playerId, coins: coins, buckets: buckets, claimedChests: claimedChests, claimedBig: claimedBig)
    }
}
