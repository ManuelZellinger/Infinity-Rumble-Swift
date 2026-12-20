import Foundation

extension AppState {
    var ownedEmotes: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: "ownedEmotes") ?? ["e_neutral", "e_blink"]) }
        set { UserDefaults.standard.set(Array(newValue), forKey: "ownedEmotes"); objectWillChange.send() }
    }

    var equippedEmote: String {
        get { UserDefaults.standard.string(forKey: "eqEmote") ?? "e_neutral" }
        set { UserDefaults.standard.set(newValue, forKey: "eqEmote"); objectWillChange.send() }
    }

    func ownsEmote(_ id: String) -> Bool { ownedEmotes.contains(id) }

    @discardableResult
    func buyEmoteWithTokens(_ e: EmoteDef) -> Bool {
        guard !ownsEmote(e.id), e.tokenPrice > 0, seasonTokens >= e.tokenPrice else { return false }
        seasonTokens -= e.tokenPrice
        var o = ownedEmotes; o.insert(e.id); ownedEmotes = o
        return true
    }

    func unlockEmoteSimulatedIAP(_ e: EmoteDef) {
        var o = ownedEmotes; o.insert(e.id); ownedEmotes = o
    }
}
