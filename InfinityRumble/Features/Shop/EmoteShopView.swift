import SwiftUI

struct EmoteShopView: View {
    @EnvironmentObject private var appState: AppState
    private var de: Bool { appState.language == "de" }

    var body: some View {
        ZStack {
            NeonBackground(animated: false)
            ScrollView {
                VStack(spacing: 12) {
                    Text(de
                          ? "Mimik zusätzlich zum Skin — z. B. Zunge bei Eliminierung."
                          : "Faces on top of skins — e.g. tongue on eliminate.")
                        .font(.caption).foregroundStyle(.secondary)

                    ForEach(EmoteCatalog.all) { e in
                        let owned = appState.ownsEmote(e.id)
                        HStack(spacing: 12) {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(e.rarity.background)
                                .frame(width: 48, height: 48)
                                .overlay(Image(systemName: "face.smiling").foregroundStyle(.white))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(e.title(de)).font(.subheadline.weight(.bold))
                                Text(de ? "Trigger: \(e.trigger)" : "Trigger: \(e.trigger)")
                                    .font(.caption2).foregroundStyle(.secondary)
                            }
                            Spacer()
                            if appState.equippedEmote == e.id {
                                Text(de ? "An" : "On").font(.caption.weight(.bold)).foregroundStyle(.green)
                            } else if owned {
                                Button(de ? "Equip" : "Equip") {
                                    appState.equippedEmote = e.id
                                    Haptics.light()
                                }
                                .font(.caption.weight(.bold))
                            } else if let price = e.priceLabel {
                                Button(price) {
                                    appState.unlockEmoteSimulatedIAP(e)
                                    Haptics.medium()
                                }
                                .font(.caption.weight(.bold))
                            } else if e.tokenPrice > 0 {
                                Button("\(e.tokenPrice) Tok") {
                                    _ = appState.buyEmoteWithTokens(e)
                                    Haptics.light()
                                }
                                .font(.caption.weight(.bold))
                                .disabled(appState.seasonTokens < e.tokenPrice)
                            } else {
                                Text("FREE").font(.caption.weight(.bold))
                            }
                        }
                        .padding(12)
                        .irGlass(14)
                    }
                }
                .padding(16)
            }
        }
        .navigationTitle(de ? "Mimik" : "Emotes")
    }
}
