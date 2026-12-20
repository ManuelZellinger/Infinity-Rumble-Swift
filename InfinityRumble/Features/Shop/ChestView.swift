import SwiftUI

struct ChestView: View {
    @EnvironmentObject private var appState: AppState
    @State private var taps = 0
    @State private var preview: ItemRarity = .common
    @State private var starReward: LootReward?
    @State private var bigRewards: [LootReward] = []
    @State private var openingBig = false
    @State private var luck: ItemRarity = .common
    private var de: Bool { appState.language == "de" }

    var body: some View {
        ZStack {
            NeonBackground(animated: !appState.reduceMotion && appState.particles)
            ScrollView {
                VStack(spacing: 16) {
                    Text(de ? "Star Drops & Big Box" : "Star Drops & Big Box")
                        .font(.title2.bold())

                    // Star chest
                    VStack(spacing: 12) {
                        Text(de ? "Star Drop (alle 10 Kübel)" : "Star Drop (every 10 buckets)")
                            .font(.headline)
                        Text(de ? "Verfügbar: \(appState.starChests)" : "Available: \(appState.starChests)")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)

                        Button {
                            handleStarTap()
                        } label: {
                            ZStack {
                                RoundedRectangle(cornerRadius: 28, style: .continuous)
                                    .fill(preview.background)
                                    .frame(height: 160)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                                            .strokeBorder(.white.opacity(0.35), lineWidth: 1.5)
                                    )
                                    .shadow(color: preview.badgeColor.opacity(0.45), radius: 18)
                                VStack(spacing: 8) {
                                    Image(systemName: taps >= 3 ? "gift.fill" : "star.circle.fill")
                                        .font(.system(size: 48))
                                        .foregroundStyle(.white)
                                    Text(preview.title(de))
                                        .font(.headline.weight(.black))
                                        .foregroundStyle(.white)
                                    Text(starHint)
                                        .font(.caption)
                                        .foregroundStyle(.white.opacity(0.9))
                                }
                            }
                        }
                        .buttonStyle(ScalePressStyle())
                        .disabled(appState.starChests <= 0 && starReward == nil)

                        if let r = starReward {
                            rewardCard(r)
                        }
                    }
                    .padding(14)
                    .irGlass(20)

                    // Big box
                    VStack(spacing: 12) {
                        Text(de ? "Big Box (alle 100 Kübel)" : "Big Box (every 100 buckets)")
                            .font(.headline)
                        Text(de ? "Verfügbar: \(appState.bigChests) · 1–20 Items" : "Available: \(appState.bigChests) · 1–20 items")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                        Text(de
                              ? "Anzahl ist zufällig. Seltenheit ändert nur die Chancen — nicht die Menge."
                              : "Count is random. Rarity only changes odds — not quantity.")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)

                        Picker(de ? "Luck-Bias" : "Luck bias", selection: $luck) {
                            ForEach(ItemRarity.allCases) { r in
                                Text(r.title(de)).tag(r)
                            }
                        }
                        .pickerStyle(.segmented)

                        Button {
                            openBig()
                        } label: {
                            Label(de ? "Big Box öffnen" : "Open Big Box", systemImage: "shippingbox.fill")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(LinearGradient(colors: [.purple, .orange], startPoint: .leading, endPoint: .trailing), in: RoundedRectangle(cornerRadius: 16))
                                .foregroundStyle(.white)
                        }
                        .buttonStyle(ScalePressStyle())
                        .disabled(appState.bigChests <= 0)

                        if !bigRewards.isEmpty {
                            Text(de ? "\(bigRewards.count) Items" : "\(bigRewards.count) items")
                                .font(.subheadline.weight(.bold))
                            ForEach(bigRewards) { r in
                                rewardCard(r)
                            }
                        }
                    }
                    .padding(14)
                    .irGlass(20)
                }
                .padding(16)
            }
        }
        .navigationTitle(de ? "Truhen" : "Chests")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var starHint: String {
        if starReward != nil { return de ? "Belohnung erhalten" : "Reward claimed" }
        if appState.starChests <= 0 { return de ? "Keine Truhe" : "No chest" }
        switch taps {
        case 0: return de ? "Tippen zum Start" : "Tap to start"
        case 1: return de ? "Nochmal tippen" : "Tap again"
        case 2: return de ? "Noch einmal…" : "One more…"
        default: return de ? "Öffnen!" : "Open!"
        }
    }

    private func handleStarTap() {
        guard appState.starChests > 0 || taps > 0 else { return }
        Haptics.light()
        if taps < 3 {
            taps += 1
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                preview = StarDropLogic.previewRarity(taps: taps)
            }
            return
        }
        // 4th interaction opens
        if let reward = appState.openStarChest(luck: luck) {
            withAnimation {
                starReward = reward
                preview = reward.rarity
            }
            taps = 0
            Haptics.medium()
        }
    }

    private func openBig() {
        guard let rewards = appState.openBigChest(luck: luck) else { return }
        withAnimation {
            bigRewards = rewards
        }
        Haptics.medium()
    }

    private func rewardCard(_ r: LootReward) -> some View {
        HStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(r.rarity.background)
                .frame(width: 40, height: 40)
            VStack(alignment: .leading) {
                Text(r.label).font(.subheadline.weight(.semibold))
                Text(r.rarity.title(de)).font(.caption2).foregroundStyle(r.rarity.badgeColor)
            }
            Spacer()
        }
        .padding(10)
        .irGlass(12)
    }
}
