import Foundation

extension AppState {
    // Economy keys stored alongside existing defaults in main AppState via these helpers

    var coins: Int {
        get { UserDefaults.standard.object(forKey: "coins") as? Int ?? 50 }
        set { UserDefaults.standard.set(newValue, forKey: "coins"); objectWillChange.send() }
    }

    var ownedWeapons: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: "ownedWeapons") ?? ["w_pistol"]) }
        set { UserDefaults.standard.set(Array(newValue), forKey: "ownedWeapons"); objectWillChange.send() }
    }
    var ownedGloves: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: "ownedGloves") ?? ["g_basic"]) }
        set { UserDefaults.standard.set(Array(newValue), forKey: "ownedGloves"); objectWillChange.send() }
    }
    var ownedSkins: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: "ownedSkins") ?? ["s_default"]) }
        set { UserDefaults.standard.set(Array(newValue), forKey: "ownedSkins"); objectWillChange.send() }
    }
    var ownedShields: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: "ownedShields") ?? ["sh_none"]) }
        set { UserDefaults.standard.set(Array(newValue), forKey: "ownedShields"); objectWillChange.send() }
    }

    var equippedWeapon: String {
        get { UserDefaults.standard.string(forKey: "eqWeapon") ?? "w_pistol" }
        set { UserDefaults.standard.set(newValue, forKey: "eqWeapon"); objectWillChange.send() }
    }
    var equippedGlove: String {
        get { UserDefaults.standard.string(forKey: "eqGlove") ?? "g_basic" }
        set { UserDefaults.standard.set(newValue, forKey: "eqGlove"); objectWillChange.send() }
    }
    var equippedSkin: String {
        get { UserDefaults.standard.string(forKey: "eqSkin") ?? "s_default" }
        set { UserDefaults.standard.set(newValue, forKey: "eqSkin"); objectWillChange.send() }
    }
    var equippedShield: String {
        get { UserDefaults.standard.string(forKey: "eqShield") ?? "sh_none" }
        set { UserDefaults.standard.set(newValue, forKey: "eqShield"); objectWillChange.send() }
    }

    var claimedChests: Int {
        get { UserDefaults.standard.object(forKey: "claimedChests") as? Int ?? 0 }
        set { UserDefaults.standard.set(newValue, forKey: "claimedChests"); objectWillChange.send() }
    }

    var availableChests: Int {
        StarDropLogic.chestsEarned(totalBuckets: max(0, paintBuckets), claimedChests: claimedChests)
    }

    func isUnlockedWeapon(_ w: WeaponDef) -> Bool {
        ownedWeapons.contains(w.id) || paintBuckets >= w.unlockBuckets
    }
    func isUnlockedGlove(_ g: GloveDef) -> Bool {
        ownedGloves.contains(g.id) || paintBuckets >= g.unlockBuckets
    }
    func isUnlockedSkin(_ s: SkinDef) -> Bool {
        ownedSkins.contains(s.id) || paintBuckets >= s.unlockBuckets
    }
    func isUnlockedShield(_ s: ShieldDef) -> Bool {
        ownedShields.contains(s.id) || paintBuckets >= s.unlockBuckets
    }

    func buyWeapon(_ w: WeaponDef) -> Bool {
        guard !ownedWeapons.contains(w.id), coins >= w.coinPrice, paintBuckets >= w.unlockBuckets else { return false }
        coins -= w.coinPrice
        var o = ownedWeapons; o.insert(w.id); ownedWeapons = o
        return true
    }
    func buyGlove(_ g: GloveDef) -> Bool {
        guard !ownedGloves.contains(g.id), coins >= g.coinPrice, paintBuckets >= g.unlockBuckets else { return false }
        coins -= g.coinPrice
        var o = ownedGloves; o.insert(g.id); ownedGloves = o
        return true
    }
    func buySkin(_ s: SkinDef) -> Bool {
        guard !ownedSkins.contains(s.id), coins >= s.coinPrice, paintBuckets >= s.unlockBuckets else { return false }
        coins -= s.coinPrice
        var o = ownedSkins; o.insert(s.id); ownedSkins = o
        return true
    }
    func buyShield(_ s: ShieldDef) -> Bool {
        guard !ownedShields.contains(s.id), coins >= s.coinPrice, paintBuckets >= s.unlockBuckets else { return false }
        coins -= s.coinPrice
        var o = ownedShields; o.insert(s.id); ownedShields = o
        return true
    }

    func grantLoot(_ reward: LootReward) {
        switch reward.kind {
        case .coins:
            coins += reward.amount
        case .weapon:
            if let id = reward.itemId { var o = ownedWeapons; o.insert(id); ownedWeapons = o }
        case .glove:
            if let id = reward.itemId { var o = ownedGloves; o.insert(id); ownedGloves = o }
        case .skin:
            if let id = reward.itemId { var o = ownedSkins; o.insert(id); ownedSkins = o }
        case .shield:
            if let id = reward.itemId { var o = ownedShields; o.insert(id); ownedShields = o }
        }
    }

    func openChest() -> LootReward? {
        guard availableChests > 0 else { return nil }
        claimedChests += 1
        let milestone = claimedChests * 10
        return StarDropLogic.roll(bucketsMilestone: milestone, languageDE: language == "de")
    }
}
