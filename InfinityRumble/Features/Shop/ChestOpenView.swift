import SwiftUI

/// Swipe-up to open — Brawl-Stars-inspired flow, original neon/glass look.
struct ChestOpenView: View {
    @EnvironmentObject private var appState: AppState
    var chestType: ChestType
    var onFinished: () -> Void

    @State private var dragY: CGFloat = 0
    @State private var opened = false
    @State private var revealStep = 0
    @State private var rewards: [LootReward] = []
    @State private var pulse = false
    @State private var shake = false

    private var de: Bool { appState.language == "de" }
    private let openThreshold: CGFloat = -90

    var body: some View {
        ZStack {
            Color.black.opacity(0.72).ignoresSafeArea()
                .onTapGesture { if opened && revealStep >= rewards.count { onFinished() } }

            VStack(spacing: 18) {
                Text(title)
                    .font(.title3.weight(.black))
                    .foregroundStyle(.white)

                if !opened {
                    chestBody
                    Text(de ? "Nach oben wischen zum Öffnen" : "Swipe up to open")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.8))
                    Image(systemName: "chevron.up.2")
                        .foregroundStyle(.cyan)
                        .offset(y: pulse ? -6 : 0)
                        .animation(.easeInOut(duration: 0.7).repeatForever(autoreverses: true), value: pulse)
                } else {
                    rewardStage
                }
            }
            .padding(20)
        }
        .onAppear { pulse = true }
    }

    private var title: String {
        switch chestType {
        case .star: return de ? "STAR DROP" : "STAR DROP"
        case .big: return de ? "BIG BOX" : "BIG BOX"
        }
    }

    private var chestBody: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: chestType == .big
                            ? [Color.purple, Color.orange.opacity(0.85)]
                            : [Color.cyan.opacity(0.9), Color.blue.opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 180, height: 180)
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(
                            LinearGradient(colors: [.white.opacity(0.6), .white.opacity(0.15)], startPoint: .top, endPoint: .bottom),
                            lineWidth: 2
                        )
                )
                .shadow(color: (chestType == .big ? Color.orange : Color.cyan).opacity(0.55), radius: 24)
                .rotationEffect(.degrees(shake ? 3 : -3))

            VStack(spacing: 8) {
                Image(systemName: chestType == .big ? "shippingbox.fill" : "star.circle.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(.white)
                Text(chestType == .big ? "BIG" : "STAR")
                    .font(.caption.weight(.black))
                    .tracking(2)
                    .foregroundStyle(.white.opacity(0.9))
            }
        }
        .offset(y: min(0, dragY))
        .scaleEffect(1 + min(0.12, abs(min(0, dragY)) / 400))
        .gesture(
            DragGesture()
                .onChanged { v in
                    dragY = min(40, v.translation.height)
                    shake = abs(dragY) > 20
                }
                .onEnded { v in
                    if v.translation.height < openThreshold {
                        openChest()
                    } else {
                        withAnimation(.spring()) { dragY = 0; shake = false }
                    }
                }
        )
        .accessibilityLabel(de ? "Truhe nach oben wischen" : "Swipe chest up")
    }

    private var rewardStage: some View {
        VStack(spacing: 14) {
            if revealStep < rewards.count {
                let r = rewards[revealStep]
                rewardCard(r)
                    .transition(.scale.combined(with: .opacity))
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                        revealStep += 1
                    }
                    Haptics.light()
                } label: {
                    Text(revealStep + 1 >= rewards.count
                          ? (de ? "Fertig" : "Done")
                          : (de ? "Weiter · \(revealStep + 1)/\(rewards.count)" : "Next · \(revealStep + 1)/\(rewards.count)"))
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(Color.white.opacity(0.15), in: RoundedRectangle(cornerRadius: 16))
                        .foregroundStyle(.white)
                }
            } else {
                Text(de ? "Alles eingesammelt" : "All collected")
                    .foregroundStyle(.white)
                Button(de ? "Schließen" : "Close") { onFinished() }
                    .buttonStyle(.borderedProminent)
            }
        }
    }

    private func rewardCard(_ r: LootReward) -> some View {
        VStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(r.rarity.background)
                .frame(width: 140, height: 140)
                .overlay(
                    VStack(spacing: 6) {
                        Image(systemName: icon(for: r.kind))
                            .font(.system(size: 36))
                            .foregroundStyle(.white)
                        Text(r.rarity.title(de))
                            .font(.caption.weight(.black))
                            .foregroundStyle(.white)
                    }
                )
                .shadow(color: r.rarity.badgeColor.opacity(0.5), radius: 16)
            Text(r.label)
                .font(.title3.weight(.bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            // Show ball power if skin
            if r.kind == .skin, let id = r.itemId {
                let p = BallPowerCatalog.power(forSkinId: id)
                if p.key != .none {
                    Text(p.title(de) + " — " + p.detail(de))
                        .font(.caption)
                        .foregroundStyle(.cyan)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
            }
        }
    }

    private func icon(for kind: LootKind) -> String {
        switch kind {
        case .coins: return "circle.circle.fill"
        case .weapon: return "target"
        case .glove: return "hand.raised.fill"
        case .skin: return "circle.circle"
        case .shield: return "shield.fill"
        }
    }

    private func openChest() {
        guard !opened else { return }
        Haptics.medium()
        let luck = ItemRarity.common
        switch chestType {
        case .star:
            if let one = appState.openStarChest(luck: luck) {
                rewards = [one]
            } else { onFinished(); return }
        case .big:
            if let many = appState.openBigChest(luck: luck) {
                rewards = many
            } else { onFinished(); return }
        }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
            opened = true
            dragY = 0
            revealStep = 0
        }
    }
}
