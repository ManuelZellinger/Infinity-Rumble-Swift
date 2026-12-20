import Foundation

extension AppState {
    private var uds: UserDefaults { UserDefaults.standard }

    var seasonTokens: Int {
        get { uds.object(forKey: "seasonTokens") as? Int ?? 0 }
        set { uds.set(max(0, newValue), forKey: "seasonTokens"); objectWillChange.send() }
    }

    var passActive: Bool {
        get { uds.bool(forKey: "passActive") }
        set { uds.set(newValue, forKey: "passActive"); objectWillChange.send() }
    }

    var tokenUnlocks: Int {
        get { uds.object(forKey: "tokenUnlocks") as? Int ?? 0 }
        set { uds.set(max(0, newValue), forKey: "tokenUnlocks"); objectWillChange.send() }
    }

    var ownedPremiumSkins: Set<String> {
        get { Set(uds.stringArray(forKey: "ownedPremiumSkins") ?? []) }
        set { uds.set(Array(newValue), forKey: "ownedPremiumSkins"); objectWillChange.send() }
    }

    func activatePassSimulated() { passActive = true }

    func purchaseCoinPackSimulated(_ pack: CoinPack) {
        let bonus = pack.coins * pack.bonusPercent / 100
        coins += pack.coins + bonus
    }

    func purchaseDealSimulated(_ d: DealOffer) {
        coins += d.coinGrant
        seasonTokens += d.tokenGrant
    }

    func purchasePremiumSkinSimulated(_ skin: PremiumSkin) {
        var o = ownedPremiumSkins; o.insert(skin.id); ownedPremiumSkins = o
        var skins = ownedSkins; skins.insert(skin.id); ownedSkins = skins
    }

    func questCoinReward(_ base: Int) -> Int {
        if passActive { return base + base * IRPass.coinBonusPercent / 100 }
        return base
    }

    func questTokenReward(base: Int = 10) -> Int {
        if passActive { return base + base * IRPass.tokenBonusPercent / 100 }
        return base
    }

    func claimQuestStacked(_ q: QuestDef) -> Bool {
        guard !claimedQuestIds.contains(q.id) else { return false }
        let prog = questProgress[q.progressKey, default: 0]
        guard prog >= q.target else { return false }
        var c = claimedQuestIds; c.insert(q.id); claimedQuestIds = c
        coins += questCoinReward(q.coinReward)
        seasonTokens += questTokenReward()
        return true
    }

    func skipQuestWithPass(_ q: QuestDef) -> Bool {
        guard passActive, IRPass.canSkipQuests else { return false }
        var c = claimedQuestIds; c.insert(q.id); claimedQuestIds = c
        seasonTokens += questTokenReward(base: 3)
        return true
    }

    func nextTokenCost() -> Int { TokenTrack.nextCost(unlockedCount: tokenUnlocks) }
    func canAffordTokenUnlock() -> Bool { seasonTokens >= nextTokenCost() }

    func allOwnedItemIds() -> Set<String> {
        ownedWeapons.union(ownedGloves).union(ownedSkins).union(ownedShields).union(ownedPremiumSkins)
    }

    func pickTokenUnlock(_ reward: TokenTrackReward) -> Bool {
        guard canAffordTokenUnlock() else { return false }
        seasonTokens -= nextTokenCost()
        tokenUnlocks += 1
        switch reward.kind {
        case .coins: coins += 80
        case .weapon:
            var o = ownedWeapons; o.insert(reward.itemId); ownedWeapons = o
        case .glove:
            var o = ownedGloves; o.insert(reward.itemId); ownedGloves = o
        case .skin:
            var o = ownedSkins; o.insert(reward.itemId); ownedSkins = o
        case .shield:
            var o = ownedShields; o.insert(reward.itemId); ownedShields = o
        }
        return true
    }
}
