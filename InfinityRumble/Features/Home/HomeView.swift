import SwiftUI
import TipKit

struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @Binding var path: NavigationPath
    @Environment(\.horizontalSizeClass) private var hSize
    @State private var appear = false
    private let playTip = PlayTip()
    private var de: Bool { appState.language == "de" }

    var body: some View {
        ZStack {
            NeonBackground(animated: !appState.reduceMotion && appState.particles)
            ScrollView {
                VStack(spacing: 14) {
                    topBar
                    heroPlay
                    passBanner
                    chestBanner
                    modeStrip
                    statsRow
                    TipView(playTip).tipBackground(.ultraThinMaterial).opacity(0.95)
                    actionGrid
                    footerNote
                }
                .padding(.horizontal, hSize == .compact ? 14 : 24)
                .padding(.top, 10)
                .padding(.bottom, 28)
                .irAdaptiveWidth()
                .opacity(appear ? 1 : 0)
                .offset(y: appear ? 0 : 12)
            }
            .scrollIndicators(.hidden)
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            withAnimation(appState.reduceMotion ? .none : .spring(response: 0.45, dampingFraction: 0.86)) {
                appear = true
            }
        }
    }

    private var topBar: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [.cyan, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 48, height: 48)
                Text(String((appState.profile?.displayName ?? "?").prefix(1)).uppercased())
                    .font(.title2.bold()).foregroundStyle(.white)
            }
            .overlay(Circle().strokeBorder(.white.opacity(0.35), lineWidth: 1.5))
            VStack(alignment: .leading, spacing: 2) {
                Text(appState.profile?.displayName ?? appState.t("Gast", "Guest"))
                    .font(.subheadline.weight(.semibold)).lineLimit(1)
                Text("ID \(appState.playerID)").font(.caption2.monospaced()).foregroundStyle(.secondary)
            }
            Spacer()
            HStack(spacing: 6) {
                Label("\(appState.coins)", systemImage: "circle.circle.fill").foregroundStyle(.yellow)
                Label("\(appState.seasonTokens)", systemImage: "hexagon.fill").foregroundStyle(.cyan)
                Label("\(appState.paintBuckets)", systemImage: "paintbucket.fill").foregroundStyle(.orange)
            }
            .font(.caption2.weight(.bold).monospacedDigit())
            .padding(6).irGlass(10)
            Button { path.append(AppScreen.settings) } label: {
                Image(systemName: "gearshape.fill").frame(width: 40, height: 40)
            }
            .buttonStyle(.plain).irGlass(12)
        }
        .padding(10).irGlass(20)
    }

    private var heroPlay: some View {
        Button { Haptics.medium(); path.append(AppScreen.playSetup) } label: {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(LinearGradient(colors: [Color.cyan.opacity(0.55), Color.purple.opacity(0.75)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(height: 140)
                VStack(alignment: .leading, spacing: 6) {
                    Text("INFINITY RUMBLE").font(.caption.weight(.bold)).tracking(1.2).foregroundStyle(.white.opacity(0.9))
                    Text(de ? "Bereit für die Arena?" : "Ready?").font(.title2.weight(.black)).foregroundStyle(.white)
                    Text(de ? "▶ Jetzt spielen" : "▶ Play now")
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(.white.opacity(0.2), in: Capsule())
                }
                .padding(16)
            }
        }
        .buttonStyle(ScalePressStyle())
    }

    private var passBanner: some View {
        Button { path.append(AppScreen.passQuests) } label: {
            HStack {
                Image(systemName: "ticket.fill").foregroundStyle(.yellow)
                VStack(alignment: .leading, spacing: 2) {
                    Text(SeasonInfo.current.title(de) + (appState.passActive ? " · PASS" : ""))
                        .font(.subheadline.weight(.bold))
                    Text(de ? "10 Quests · Tokens · \(IRPass.priceLabel)" : "10 quests · tokens · \(IRPass.priceLabel)")
                        .font(.caption2).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.secondary)
            }
            .padding(12).contentShape(Rectangle())
        }
        .buttonStyle(ScalePressStyle()).irGlass(16)
    }

    private var chestBanner: some View {
        Button { path.append(AppScreen.chests) } label: {
            HStack {
                Image(systemName: "gift.fill").foregroundStyle(.orange)
                Text(de ? "Star \(appState.starChests) · Big \(appState.bigChests)" : "Star \(appState.starChests) · Big \(appState.bigChests)")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.secondary)
            }
            .padding(12)
        }
        .buttonStyle(ScalePressStyle()).irGlass(16)
    }

    private var modeStrip: some View {
        HStack(spacing: 8) {
            ModeChip(title: "Box", icon: "hand.raised.fill", tint: .cyan) { appState.lastMode = "box"; path.append(AppScreen.playSetup) }
            ModeChip(title: de ? "Schuss" : "Shoot", icon: "target", tint: .red) { appState.lastMode = "block"; path.append(AppScreen.playSetup) }
            ModeChip(title: de ? "Farbe" : "Paint", icon: "paintpalette.fill", tint: .pink) { appState.lastMode = "colorFight"; path.append(AppScreen.playSetup) }
        }
    }

    private var statsRow: some View {
        HStack(spacing: 8) {
            StatTile(title: de ? "Kübel" : "Buckets", value: "\(appState.paintBuckets)", icon: "paintbucket.fill", tint: .orange)
            StatTile(title: de ? "Münzen" : "Coins", value: "\(appState.coins)", icon: "circle.circle.fill", tint: .yellow)
            StatTile(title: "Tokens", value: "\(appState.seasonTokens)", icon: "hexagon.fill", tint: .cyan)
        }
    }

    private var actionGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
            HubCard(title: "Shop", subtitle: de ? "Waffen · Skins" : "Guns · skins", icon: "cart.fill", tint: .cyan) { path.append(AppScreen.shop) }
            HubCard(title: "Premium", subtitle: de ? "Echtgeld" : "Real money", icon: "crown.fill", tint: .yellow) { path.append(AppScreen.premium) }
            HubCard(title: de ? "Rangliste" : "Rankings", subtitle: de ? "Kübel" : "Buckets", icon: "trophy.fill", tint: .orange) { path.append(AppScreen.rankings) }
            HubCard(title: de ? "Freunde" : "Friends", subtitle: "QR", icon: "person.2.fill", tint: .purple) { path.append(AppScreen.friends) }
        }
    }

    private var footerNote: some View {
        Text(de
              ? "Pass: 2× Münzen & Tokens · Token-Unlock immer 3 Wahlmöglichkeiten."
              : "Pass: 2× coins & tokens · token unlock always 3 choices.")
            .font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
    }
}

struct ModeChip: View {
    let title: String; let icon: String; let tint: Color; let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon).foregroundStyle(tint)
                Text(title).font(.caption.weight(.semibold))
            }
            .frame(maxWidth: .infinity).padding(.vertical, 12)
        }
        .buttonStyle(ScalePressStyle()).irGlass(16)
    }
}

struct StatTile: View {
    let title: String; let value: String; let icon: String; let tint: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon).font(.caption.weight(.bold)).foregroundStyle(tint)
            Text(value).font(.title3.weight(.bold).monospacedDigit())
            Text(title).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(12).irGlass(16)
    }
}

struct HubCard: View {
    let title: String; let subtitle: String; let icon: String; let tint: Color; let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: icon).font(.title2).foregroundStyle(tint)
                Text(title).font(.subheadline.weight(.bold))
                Text(subtitle).font(.caption2).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(14)
        }
        .buttonStyle(ScalePressStyle()).irGlass(18)
    }
}

struct ScalePressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}
