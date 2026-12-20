import SwiftUI

struct PremiumShopView: View {
    @EnvironmentObject private var appState: AppState
    private var de: Bool { appState.language == "de" }

    var body: some View {
        ZStack {
            NeonBackground(animated: false)
            ScrollView {
                VStack(spacing: 14) {
                    Text(de ? "Echtgeld · Special Skins & Münzen" : "Real money · special skins & coins")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    ForEach(PremiumCatalog.skins) { s in
                        let owned = appState.ownedPremiumSkins.contains(s.id)
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(s.rarity.background)
                                    .frame(width: 56, height: 56)
                                    .overlay(Image(systemName: "sparkles").foregroundStyle(.white))
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(s.title(de)).font(.headline)
                                    Text(s.power(de)).font(.caption).foregroundStyle(.cyan)
                                    Text(s.rarity.title(de)).font(.caption2).foregroundStyle(s.rarity.badgeColor)
                                }
                                Spacer()
                                if owned {
                                    Text(de ? "Besitz" : "Owned").font(.caption.weight(.bold)).foregroundStyle(.green)
                                } else {
                                    Button {
                                        appState.purchasePremiumSkinSimulated(s)
                                        Haptics.medium()
                                    } label: {
                                        Text(s.priceLabel)
                                            .font(.subheadline.weight(.bold))
                                            .padding(.horizontal, 12).padding(.vertical, 8)
                                            .background(Color.yellow.opacity(0.3), in: Capsule())
                                    }
                                }
                            }
                        }
                        .padding(12)
                        .irGlass(16)
                    }

                    Text(de ? "Münzen kaufen" : "Buy coins").font(.headline).frame(maxWidth: .infinity, alignment: .leading)

                    ForEach(PremiumCatalog.coinPacks) { p in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(p.title(de)).font(.subheadline.weight(.semibold))
                                Text("\(p.coins) 💰").font(.caption.monospacedDigit()).foregroundStyle(.yellow)
                            }
                            Spacer()
                            Button {
                                appState.purchaseCoinPackSimulated(p)
                                Haptics.medium()
                            } label: {
                                Text(p.priceLabel)
                                    .font(.subheadline.weight(.bold))
                                    .padding(.horizontal, 12).padding(.vertical, 8)
                                    .background(Color.green.opacity(0.25), in: Capsule())
                            }
                        }
                        .padding(12)
                        .irGlass(14)
                    }

                    Text(de
                          ? "Hinweis: Käufe sind als StoreKit-Simulation markiert — vor Release echte Product IDs anbinden."
                          : "Note: purchases are StoreKit simulations — wire real product IDs before release.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .padding(16)
            }
        }
        .navigationTitle(de ? "Premium" : "Premium")
    }
}
