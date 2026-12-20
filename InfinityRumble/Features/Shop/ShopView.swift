import SwiftUI

struct ShopView: View {
    @EnvironmentObject private var appState: AppState
    @State private var tab = 0
    private var de: Bool { appState.language == "de" }

    var body: some View {
        ZStack {
            NeonBackground(animated: !appState.reduceMotion && appState.particles)
            VStack(spacing: 0) {
                currencyBar
                Picker("", selection: $tab) {
                    Text(de ? "Waffen" : "Guns").tag(0)
                    Text(de ? "Handschuhe" : "Gloves").tag(1)
                    Text("Skins").tag(2)
                    Text(de ? "Schilde" : "Shields").tag(3)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)

                ScrollView {
                    LazyVStack(spacing: 10) {
                        switch tab {
                        case 0: weaponList
                        case 1: gloveList
                        case 2: skinList
                        default: shieldList
                        }
                    }
                    .padding(16)
                }
            }
        }
        .navigationTitle(de ? "Shop" : "Shop")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var currencyBar: some View {
        HStack {
            Label("\(appState.coins)", systemImage: "circle.circle.fill")
                .foregroundStyle(.yellow)
            Spacer()
            Label("\(appState.paintBuckets)", systemImage: "paintbucket.fill")
                .foregroundStyle(.orange)
            Spacer()
            Label("\(appState.starChests)", systemImage: "star.circle.fill")
                .foregroundStyle(.cyan)
            Label("\(appState.bigChests)", systemImage: "shippingbox.fill")
                .foregroundStyle(.purple)
        }
        .font(.subheadline.weight(.bold).monospacedDigit())
        .padding(12)
        .irGlass(14)
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var weaponList: some View {
        ForEach(Catalog.weapons) { w in
            ShopRow(
                title: w.title(de),
                rarity: w.rarity,
                stats: de
                    ? "Reichweite \(String(format: "%.1f", w.range)) · Rate \(String(format: "%.1f", w.fireRate)) · Dmg \(String(format: "%.1f", w.damage))"
                    : "Range \(String(format: "%.1f", w.range)) · Rate \(String(format: "%.1f", w.fireRate)) · Dmg \(String(format: "%.1f", w.damage))",
                needBuckets: w.unlockBuckets,
                price: w.coinPrice,
                owned: appState.ownsWeapon(w.id),
                equipped: appState.equippedWeapon == w.id,
                unlockedByBuckets: appState.canUnlockByBuckets(w.unlockBuckets)
            ) {
                if appState.ownsWeapon(w.id) {
                    appState.equippedWeapon = w.id
                } else {
                    _ = appState.buyWeapon(w)
                }
                Haptics.light()
            }
        }
    }

    private var gloveList: some View {
        ForEach(Catalog.gloves) { g in
            ShopRow(
                title: g.title(de),
                rarity: g.rarity,
                stats: de
                    ? "Seite \(g.side) · Knockback \(String(format: "%.2f", g.knockback)) · Diff \(String(format: "%.2f", g.difficulty))"
                    : "Side \(g.side) · KB \(String(format: "%.2f", g.knockback)) · Diff \(String(format: "%.2f", g.difficulty))",
                needBuckets: g.unlockBuckets,
                price: g.coinPrice,
                owned: appState.ownsGlove(g.id),
                equipped: appState.equippedGlove == g.id,
                unlockedByBuckets: appState.canUnlockByBuckets(g.unlockBuckets)
            ) {
                if appState.ownsGlove(g.id) { appState.equippedGlove = g.id }
                else { _ = appState.buyGlove(g) }
                Haptics.light()
            }
        }
    }

    private var skinList: some View {
        ForEach(Catalog.skins) { s in
            ShopRow(
                title: s.title(de),
                rarity: s.rarity,
                stats: de ? "Muster \(s.patternId) · Größe \(String(format: "%.2f", s.ballScale))" : "Pattern \(s.patternId) · Scale \(String(format: "%.2f", s.ballScale))",
                needBuckets: s.unlockBuckets,
                price: s.coinPrice,
                owned: appState.ownsSkin(s.id),
                equipped: appState.equippedSkin == s.id,
                unlockedByBuckets: appState.canUnlockByBuckets(s.unlockBuckets)
            ) {
                if appState.ownsSkin(s.id) {
                    appState.equippedSkin = s.id
                    if let skin = Catalog.skin(s.id) {
                        var p = appState.profile ?? PlayerProfile(firstName: "", lastName: "", faceId: 0, patternId: 0)
                        p.patternId = skin.patternId
                        p.faceId = skin.faceId
                        appState.saveProfile(p)
                    }
                } else { _ = appState.buySkin(s) }
                Haptics.light()
            }
        }
    }

    private var shieldList: some View {
        ForEach(Catalog.shields) { s in
            ShopRow(
                title: s.title(de),
                rarity: s.rarity,
                stats: de ? "Stärke \(String(format: "%.2f", s.strength)) · CD \(String(format: "%.0f", s.cooldown))s" : "STR \(String(format: "%.2f", s.strength)) · CD \(String(format: "%.0f", s.cooldown))s",
                needBuckets: s.unlockBuckets,
                price: s.coinPrice,
                owned: appState.ownsShield(s.id),
                equipped: appState.equippedShield == s.id,
                unlockedByBuckets: appState.canUnlockByBuckets(s.unlockBuckets)
            ) {
                if appState.ownsShield(s.id) { appState.equippedShield = s.id }
                else { _ = appState.buyShield(s) }
                Haptics.light()
            }
        }
    }
}

struct ShopRow: View {
    let title: String
    let rarity: ItemRarity
    let stats: String
    let needBuckets: Int
    let price: Int
    let owned: Bool
    let equipped: Bool
    let unlockedByBuckets: Bool
    let action: () -> Void
    @EnvironmentObject private var appState: AppState

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(rarity.background)
                    .frame(width: 52, height: 52)
                    .overlay(
                        Text(rarity.title(appState.language == "de"))
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                            .padding(4)
                    )
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.subheadline.weight(.bold))
                    Text(stats).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
                    if !unlockedByBuckets {
                        Text(appState.language == "de" ? "Ab \(needBuckets) Kübel" : "From \(needBuckets) buckets")
                            .font(.caption2).foregroundStyle(.orange)
                    }
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    if equipped {
                        Text(appState.language == "de" ? "An" : "On")
                            .font(.caption.weight(.bold)).foregroundStyle(.green)
                    } else if owned {
                        Text(appState.language == "de" ? "Equip" : "Equip")
                            .font(.caption.weight(.bold)).foregroundStyle(.cyan)
                    } else if price == 0 && unlockedByBuckets {
                        Text("FREE").font(.caption.weight(.bold))
                    } else {
                        Text("\(price)💰").font(.caption.weight(.bold).monospacedDigit())
                    }
                }
            }
            .padding(12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .irGlass(16)
        .opacity(unlockedByBuckets || owned ? 1 : 0.55)
    }
}
