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
        .irHandoff(type: IRUserActivity.playType, title: "Infinity Rumble")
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
                Text(avatarLetter).font(.title2.bold()).foregroundStyle(.white)
            }
            .overlay(Circle().strokeBorder(.white.opacity(0.35), lineWidth: 1.5))

            VStack(alignment: .leading, spacing: 2) {
                Text(appState.profile?.displayName ?? appState.t("Gast", "Guest"))
                    .font(.subheadline.weight(.semibold)).lineLimit(1)
                Text("ID \(appState.playerID)")
                    .font(.caption2.monospaced()).foregroundStyle(.secondary)
            }
            Spacer(minLength: 6)
            HStack(spacing: 6) {
                Label("\(appState.coins)", systemImage: "circle.circle.fill")
                    .foregroundStyle(.yellow)
                Label("\(appState.paintBuckets)", systemImage: "paintbucket.fill")
                    .foregroundStyle(.orange)
            }
            .font(.caption.weight(.bold).monospacedDigit())
            .padding(.horizontal, 8).padding(.vertical, 6)
            .irGlass(10)

            Button { Haptics.light(); path.append(AppScreen.settings) } label: {
                Image(systemName: "gearshape.fill").frame(width: 40, height: 40)
            }
            .buttonStyle(.plain).irGlass(12).irTouchTarget(44)
        }
        .padding(.horizontal, 12).padding(.vertical, 10)
        .irGlass(20)
    }

    private var avatarLetter: String {
        String((appState.profile?.displayName ?? "?").prefix(1)).uppercased()
    }

    private var heroPlay: some View {
        Button { Haptics.medium(); path.append(AppScreen.playSetup) } label: {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(LinearGradient(colors: [Color.cyan.opacity(0.55), Color.purple.opacity(0.75), Color.black.opacity(0.4)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(LinearGradient(colors: [.white.opacity(0.5), .cyan.opacity(0.2)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.2))
                    .frame(height: hSize == .compact ? 140 : 160)
                VStack(alignment: .leading, spacing: 6) {
                    Text("INFINITY RUMBLE").font(.caption.weight(.bold)).tracking(1.2).foregroundStyle(.white.opacity(0.85))
                    Text(de ? "Bereit für die Arena?" : "Ready for the arena?").font(.title2.weight(.black)).foregroundStyle(.white)
                    HStack(spacing: 8) {
                        Image(systemName: "play.fill")
                        Text(de ? "Jetzt spielen" : "Play now").fontWeight(.bold)
                    }
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .background(.white.opacity(0.18), in: Capsule())
                    .padding(.top, 4)
                }
                .padding(18)
            }
        }
        .buttonStyle(ScalePressStyle())
        .shadow(color: .cyan.opacity(0.28), radius: 16, y: 6)
    }

    private var chestBanner: some View {
        Button { Haptics.light(); path.append(AppScreen.chests) } label: {
            HStack {
                Image(systemName: "gift.fill").foregroundStyle(.yellow)
                VStack(alignment: .leading, spacing: 2) {
                    Text(de ? "Star Drops & Big Box" : "Star Drops & Big Box").font(.subheadline.weight(.bold))
                    Text(de
                          ? "Star \(appState.starChests) · Big \(appState.bigChests) (1–20 Items)"
                          : "Star \(appState.starChests) · Big \(appState.bigChests) (1–20 items)")
                        .font(.caption2).foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.secondary)
            }
            .padding(12)
            .contentShape(Rectangle())
        }
        .buttonStyle(ScalePressStyle())
        .irGlass(16)
    }

    private var modeStrip: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(de ? "Modi" : "Modes").font(.subheadline.weight(.semibold)).foregroundStyle(.secondary).padding(.leading, 4)
            HStack(spacing: 8) {
                ModeChip(title: "Box", icon: "hand.raised.fill", tint: .cyan) {
                    appState.lastMode = "box"; Haptics.light(); path.append(AppScreen.playSetup)
                }
                ModeChip(title: de ? "Schießen" : "Shoot", icon: "target", tint: .red) {
                    appState.lastMode = "block"; Haptics.light(); path.append(AppScreen.playSetup)
                }
                ModeChip(title: de ? "Farbe" : "Paint", icon: "paintpalette.fill", tint: .pink) {
                    appState.lastMode = "colorFight"; Haptics.light(); path.append(AppScreen.playSetup)
                }
            }
        }
    }

    private var statsRow: some View {
        HStack(spacing: 8) {
            StatTile(title: de ? "Kübel" : "Buckets", value: "\(appState.paintBuckets)", icon: "paintbucket.fill", tint: .orange)
            StatTile(title: de ? "Münzen" : "Coins", value: "\(appState.coins)", icon: "circle.circle.fill", tint: .yellow)
            StatTile(title: de ? "Freunde" : "Friends", value: "\(appState.friends.count)", icon: "person.2.fill", tint: .purple)
        }
    }

    private var actionGrid: some View {
        GlassEffectContainerIfAvailable(spacing: 28) {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                HubCard(title: de ? "Shop" : "Shop", subtitle: de ? "Waffen · Skins" : "Guns · skins", icon: "cart.fill", tint: .cyan) {
                    Haptics.light(); path.append(AppScreen.shop)
                }
                HubCard(title: de ? "Rangliste" : "Rankings", subtitle: de ? "Farbkübel" : "Buckets", icon: "trophy.fill", tint: .yellow) {
                    Haptics.light(); path.append(AppScreen.rankings)
                }
                HubCard(title: "Quests", subtitle: de ? "Unendlich" : "Infinite", icon: "checkmark.seal.fill", tint: .mint) {
                    Haptics.light(); path.append(AppScreen.quests)
                }
                HubCard(title: de ? "Freunde" : "Friends", subtitle: "QR", icon: "person.2.fill", tint: .purple) {
                    Haptics.light(); path.append(AppScreen.friends)
                }
            }
        }
    }

    private var footerNote: some View {
        Text(de
              ? "10 Kübel = Star Drop · 100 Kübel = Big Box (1–20). Legendär = bessere Chancen."
              : "10 buckets = Star Drop · 100 = Big Box (1–20). Legendary = better odds.")
            .font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
            .frame(maxWidth: .infinity).padding(.top, 4)
    }
}

struct ModeChip: View {
    let title: String; let icon: String; let tint: Color; let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon).font(.title3.weight(.semibold)).foregroundStyle(tint)
                Text(title).font(.caption.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity).padding(.vertical, 12).contentShape(Rectangle())
        }
        .buttonStyle(ScalePressStyle()).irGlass(16)
    }
}

struct StatTile: View {
    let title: String; let value: String; let icon: String; let tint: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon).font(.caption.weight(.bold)).foregroundStyle(tint)
            Text(value).font(.title3.weight(.bold).monospacedDigit()).lineLimit(1).minimumScaleFactor(0.7)
            Text(title).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(12).irGlass(16)
    }
}

struct HubCard: View {
    let title: String; let subtitle: String; let icon: String; let tint: Color; let action: () -> Void
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: icon).font(.title2.weight(.semibold)).foregroundStyle(tint)
                    .frame(width: 36, height: 36)
                    .background(tint.opacity(0.15), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                Text(title).font(.subheadline.weight(.bold))
                Text(subtitle).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(14).contentShape(Rectangle())
        }
        .buttonStyle(ScalePressStyle()).irGlass(18).irTouchTarget(44)
    }
}

struct ScalePressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
