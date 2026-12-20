import Foundation

extension AppState {
    private var ud: UserDefaults { UserDefaults.standard }

    var coins: Int {
        get { ud.object(forKey: "coins") as? Int ?? 50 }
        set {
            ud.set(max(0, newValue), forKey: "coins")
            reseal()
            objectWillChange.send()
        }
    }

    var claimedStarChests: Int {
        get { ud.object(forKey: "claimedStarChests") as? Int ?? 0 }
        set { ud.set(max(0, newValue), forKey: "claimedStarChests"); reseal(); objectWillChange.send() }
    }
    var claimedBigChests: Int {
        get { ud.object(forKey: "claimedBigChests") as? Int ?? 0 }
        set { ud.set(max(0, newValue), forKey: "claimedBigChests"); reseal(); objectWillChange.send() }
    }

    var starChests: Int { StarDropLogic.starChestsAvailable(buckets: max(0, paintBuckets), claimed: claimedStarChests) }
    var bigChests: Int { StarDropLogic.bigChestsAvailable(buckets: max(0, paintBuckets), claimed: claimedBigChests) }

    var ownedWeapons: Set<String> {
        get { Set(ud.stringArray(forKey: "ownedWeapons") ?? ["w_pistol"]) }
        set { ud.set(Array(newValue), forKey: "ownedWeapons"); objectWillChange.send() }
    }
    var ownedGloves: Set<String> {
        get { Set(ud.stringArray(forKey: "ownedGloves") ?? ["g_basic"]) }
        set { ud.set(Array(newValue), forKey: "ownedGloves"); objectWillChange.send() }
    }
    var ownedSkins: Set<String> {
        get { Set(ud.stringArray(forKey: "ownedSkins") ?? ["s_default"]) }
        set { ud.set(Array(newValue), forKey: "ownedSkins"); objectWillChange.send() }
    }
    var ownedShields: Set<String> {
        get { Set(ud.stringArray(forKey: "ownedShields") ?? ["sh_none"]) }
        set { ud.set(Array(newValue), forKey: "ownedShields"); objectWillChange.send() }
    }

    var equippedWeapon: String {
        get { ud.string(forKey: "eqWeapon") ?? "w_pistol" }
        set { ud.set(newValue, forKey: "eqWeapon"); objectWillChange.send() }
    }
    var equippedGlove: String {
        get { ud.string(forKey: "eqGlove") ?? "g_basic" }
        set { ud.set(newValue, forKey: "eqGlove"); objectWillChange.send() }
    }
    var equippedSkin: String {
        get { ud.string(forKey: "eqSkin") ?? "s_default" }
        set { ud.set(newValue, forKey: "eqSkin"); objectWillChange.send() }
    }
    var equippedShield: String {
        get { ud.string(forKey: "eqShield") ?? "sh_none" }
        set { ud.set(newValue, forKey: "eqShield"); objectWillChange.send() }
    }

    var questProgress: [String: Int] {
        get { (ud.dictionary(forKey: "questProgress") as? [String: Int]) ?? [:] }
        set { ud.set(newValue, forKey: "questProgress"); objectWillChange.send() }
    }
    var claimedQuestIds: Set<String> {
        get { Set(ud.stringArray(forKey: "claimedQuests") ?? []) }
        set { ud.set(Array(newValue), forKey: "claimedQuests"); objectWillChange.send() }
    }

    func reseal() {
        SecureEconomy.storeSeal(
            playerId: playerID,
            coins: coins,
            buckets: paintBuckets,
            claimedChests: claimedStarChests,
            claimedBig: claimedBigChests
        )
    }

    func integrityOK() -> Bool {
        SecureEconomy.verifySeal(
            playerId: playerID,
            coins: coins,
            buckets: paintBuckets,
            claimedChests: claimedStarChests,
            claimedBig: claimedBigChests
        )
    }

    /// Call after paintBuckets changes from matches
    func afterBucketsChanged() {
        reseal()
        objectWillChange.send()
    }

    func ownsWeapon(_ id: String) -> Bool { ownedWeapons.contains(id) }
    func ownsGlove(_ id: String) -> Bool { ownedGloves.contains(id) }
    func ownsSkin(_ id: String) -> Bool { ownedSkins.contains(id) }
    func ownsShield(_ id: String) -> Bool { ownedShields.contains(id) }

    func canUnlockByBuckets(_ need: Int) -> Bool { paintBuckets >= need }

    @discardableResult
    func buyWeapon(_ w: WeaponDef) -> Bool {
        guard !ownsWeapon(w.id), canUnlockByBuckets(w.unlockBuckets), coins >= w.coinPrice else { return false }
        coins -= w.coinPrice
        var o = ownedWeapons; o.insert(w.id); ownedWeapons = o
        return true
    }
    @discardableResult
    func buyGlove(_ g: GloveDef) -> Bool {
        guard !ownsGlove(g.id), canUnlockByBuckets(g.unlockBuckets), coins >= g.coinPrice else { return false }
        coins -= g.coinPrice
        var o = ownedGloves; o.insert(g.id); ownedGloves = o
        return true
    }
    @discardableResult
    func buySkin(_ s: SkinDef) -> Bool {
        guard !ownsSkin(s.id), canUnlockByBuckets(s.unlockBuckets), coins >= s.coinPrice else { return false }
        coins -= s.coinPrice
        var o = ownedSkins; o.insert(s.id); ownedSkins = o
        return true
    }
    @discardableResult
    func buyShield(_ s: ShieldDef) -> Bool {
        guard !ownsShield(s.id), canUnlockByBuckets(s.unlockBuckets), coins >= s.coinPrice else { return false }
        coins -= s.coinPrice
        var o = ownedShields; o.insert(s.id); ownedShields = o
        return true
    }

    func grant(_ reward: LootReward) {
        switch reward.kind {
        case .coins: coins += reward.amount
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

    func openStarChest(luck: ItemRarity = .common) -> LootReward? {
        guard starChests > 0, integrityOK() else { return nil }
        claimedStarChests += 1
        let reward = StarDropLogic.openStar(languageDE: language == "de", luck: luck)
        grant(reward)
        return reward
    }

    func openBigChest(luck: ItemRarity = .common) -> [LootReward]? {
        guard bigChests > 0, integrityOK() else { return nil }
        claimedBigChests += 1
        let rewards = StarDropLogic.openBig(languageDE: language == "de", luck: luck)
        rewards.forEach(grant)
        return rewards
    }

    func addQuestProgress(key: String, by: Int = 1) {
        var p = questProgress
        p[key, default: 0] += by
        questProgress = p
    }

    func claimQuest(_ q: QuestDef) -> Bool {
        guard !claimedQuestIds.contains(q.id) else { return false }
        let prog = questProgress[q.progressKey, default: 0]
        guard prog >= q.target else { return false }
        var c = claimedQuestIds; c.insert(q.id); claimedQuestIds = c
        coins += q.coinReward
        return true
    }
}
