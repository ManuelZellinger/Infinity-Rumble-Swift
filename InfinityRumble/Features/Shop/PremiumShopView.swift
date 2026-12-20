import SwiftUI

struct PremiumShopView: View {
    @EnvironmentObject private var appState: AppState
    private var de: Bool { appState.language == "de" }
    private var deals: [DealOffer] { PremiumCatalog.dealsToday() }

    var body: some View {
        ZStack {
            NeonBackground(animated: false)
            ScrollView {
                VStack(spacing: 14) {
                    // Daily deals
                    VStack(alignment: .leading, spacing: 8) {
                        Text(de ? "Heutige Angebote" : "Today's deals")
                            .font(.headline)
                        Text(de ? "Wechseln täglich" : "Rotate daily")
                            .font(.caption2).foregroundStyle(.secondary)
                        ForEach(deals) { d in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(d.title(de)).font(.subheadline.weight(.bold))
                                    Text(d.detail(de)).font(.caption).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Button {
                                    appState.purchaseDealSimulated(d)
                                    Haptics.medium()
                                } label: {
                                    Text(d.priceLabel)
                                        .font(.subheadline.weight(.bold))
                                        .padding(.horizontal, 12).padding(.vertical, 8)
                                        .background(
                                            LinearGradient(colors: [.orange, .pink], startPoint: .leading, endPoint: .trailing),
                                            in: Capsule()
                                        )
                                        .foregroundStyle(.white)
                                }
                            }
                            .padding(12)
                            .irGlass(14)
                        }
                    }

                    Text(de ? "Special Skins" : "Special skins").font(.headline).frame(maxWidth: .infinity, alignment: .leading)

                    ForEach(PremiumCatalog.skins) { s in
                        let owned = appState.ownedPremiumSkins.contains(s.id)
                        HStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(s.rarity.background)
                                .frame(width: 52, height: 52)
                                .overlay(Image(systemName: "sparkles").foregroundStyle(.white))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(s.title(de)).font(.subheadline.weight(.bold))
                                Text(s.power(de)).font(.caption).foregroundStyle(.cyan)
                            }
                            Spacer()
                            if owned {
                                Text(de ? "Besitz" : "Owned").font(.caption.weight(.bold)).foregroundStyle(.green)
                            } else {
                                Button(s.priceLabel) {
                                    appState.purchasePremiumSkinSimulated(s)
                                    Haptics.medium()
                                }
                                .font(.caption.weight(.bold))
                            }
                        }
                        .padding(12)
                        .irGlass(14)
                    }

                    Text(de ? "Münzen" : "Coins").font(.headline).frame(maxWidth: .infinity, alignment: .leading)

                    ForEach(PremiumCatalog.coinPacks) { p in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(p.title(de)).font(.subheadline.weight(.semibold))
                                Text("\(p.coins)💰" + (p.bonusPercent > 0 ? " +\(p.bonusPercent)%" : ""))
                                    .font(.caption.monospacedDigit()).foregroundStyle(.yellow)
                            }
                            Spacer()
                            Button(p.priceLabel) {
                                appState.purchaseCoinPackSimulated(p)
                                Haptics.medium()
                            }
                            .font(.caption.weight(.bold))
                        }
                        .padding(12)
                        .irGlass(14)
                    }

                    Text(de
                          ? "Pass: \(IRPass.priceLabel) · +\(IRPass.coinBonusPercent)% Münzen/Tokens aus Quests · Skip"
                          : "Pass: \(IRPass.priceLabel) · +\(IRPass.coinBonusPercent)% quest coins/tokens · skip")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .padding(16)
            }
        }
        .navigationTitle(de ? "Premium" : "Premium")
    }
}
