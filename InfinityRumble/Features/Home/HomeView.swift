import SwiftUI
import TipKit

/// Game-style Home Hub — klar, schnell, nicht nur eine Button-Liste.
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
                    modeStrip
                    statsRow
                    TipView(playTip)
                        .tipBackground(.ultraThinMaterial)
                        .opacity(0.95)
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

    // MARK: - Top profile bar

    private var topBar: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [.cyan, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 48, height: 48)
                Text(avatarLetter)
                    .font(.title2.bold())
                    .foregroundStyle(.white)
            }
            .overlay(Circle().strokeBorder(.white.opacity(0.35), lineWidth: 1.5))

            VStack(alignment: .leading, spacing: 2) {
                Text(appState.profile?.displayName ?? appState.t("Gast", "Guest"))
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                Text("ID \(appState.playerID)")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 8)

            Label {
                Text("\(appState.paintBuckets)")
                    .font(.subheadline.weight(.bold).monospacedDigit())
            } icon: {
                Image(systemName: "paintbucket.fill")
                    .foregroundStyle(LinearGradient(colors: [.pink, .orange], startPoint: .top, endPoint: .bottom))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .irGlass(12)

            Button {
                Haptics.light()
                path.append(AppScreen.settings)
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.body.weight(.semibold))
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.plain)
            .irGlass(12)
            .irTouchTarget(44)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .irGlass(20)
    }

    private var avatarLetter: String {
        String((appState.profile?.displayName ?? "?").prefix(1)).uppercased()
    }

    // MARK: - Hero Play

    private var heroPlay: some View {
        Button {
            Haptics.medium()
            path.append(AppScreen.playSetup)
        } label: {
            ZStack(alignment: .bottomLeading) {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.cyan.opacity(0.55),
                                Color.purple.opacity(0.75),
                                Color.black.opacity(0.4)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .strokeBorder(
                                LinearGradient(colors: [.white.opacity(0.5), .cyan.opacity(0.2)], startPoint: .topLeading, endPoint: .bottomTrailing),
                                lineWidth: 1.2
                            )
                    )
                    .frame(height: hSize == .compact ? 148 : 168)

                // Decorative orbs (cheap, no blur)
                Circle()
                    .fill(Color.cyan.opacity(0.25))
                    .frame(width: 90, height: 90)
                    .offset(x: 40, y: -30)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .allowsHitTesting(false)

                VStack(alignment: .leading, spacing: 6) {
                    Text("INFINITY RUMBLE")
                        .font(.caption.weight(.bold))
                        .tracking(1.2)
                        .foregroundStyle(.white.opacity(0.85))
                    Text(de ? "Bereit für die Arena?" : "Ready for the arena?")
                        .font(.title2.weight(.black))
                        .foregroundStyle(.white)
                    HStack(spacing: 8) {
                        Image(systemName: "play.fill")
                        Text(de ? "Jetzt spielen" : "Play now")
                            .fontWeight(.bold)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.white.opacity(0.18), in: Capsule())
                    .padding(.top, 4)
                }
                .padding(18)
            }
        }
        .buttonStyle(ScalePressStyle())
        .shadow(color: .cyan.opacity(0.28), radius: 16, y: 6)
    }

    // MARK: - Mode strip (quick chips)

    private var modeStrip: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(de ? "Modi" : "Modes")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.leading, 4)

            HStack(spacing: 8) {
                ModeChip(title: de ? "Box" : "Box", icon: "hand.raised.fill", tint: .cyan) {
                    appState.lastMode = "box"
                    Haptics.light()
                    path.append(AppScreen.playSetup)
                }
                ModeChip(title: de ? "Schießen" : "Shoot", icon: "target", tint: .red) {
                    appState.lastMode = "block"
                    Haptics.light()
                    path.append(AppScreen.playSetup)
                }
                ModeChip(title: de ? "Farbe" : "Paint", icon: "paintpalette.fill", tint: .pink) {
                    appState.lastMode = "colorFight"
                    Haptics.light()
                    path.append(AppScreen.playSetup)
                }
            }
        }
    }

    // MARK: - Stats

    private var statsRow: some View {
        HStack(spacing: 8) {
            StatTile(
                title: de ? "Kübel" : "Buckets",
                value: "\(appState.paintBuckets)",
                icon: "paintbucket.fill",
                tint: .orange
            )
            StatTile(
                title: de ? "Freunde" : "Friends",
                value: "\(appState.friends.count)",
                icon: "person.2.fill",
                tint: .purple
            )
            StatTile(
                title: de ? "Modus" : "Mode",
                value: shortMode,
                icon: "flag.fill",
                tint: .mint
            )
        }
    }

    private var shortMode: String {
        switch appState.lastMode {
        case "block": return de ? "Schuss" : "Shoot"
        case "colorFight": return de ? "Farbe" : "Paint"
        default: return "Box"
        }
    }

    // MARK: - Action grid

    private var actionGrid: some View {
        GlassEffectContainerIfAvailable(spacing: 28) {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                HubCard(
                    title: de ? "Freunde" : "Friends",
                    subtitle: de ? "QR · Rangliste" : "QR · ranking",
                    icon: "person.2.fill",
                    tint: .purple
                ) {
                    Haptics.light()
                    path.append(AppScreen.friends)
                }
                HubCard(
                    title: de ? "Kugel" : "Ball",
                    subtitle: de ? "Gesicht · Muster" : "Face · pattern",
                    icon: "circle.circle.fill",
                    tint: .cyan
                ) {
                    Haptics.light()
                    path.append(AppScreen.friends) // customizer lives under friends for now
                }
                HubCard(
                    title: de ? "Cross-Play" : "Cross-Play",
                    subtitle: "iOS · Android · Web",
                    icon: "antenna.radiowaves.left.and.right",
                    tint: .mint
                ) {
                    Haptics.light()
                    path.append(AppScreen.playSetup)
                }
                HubCard(
                    title: de ? "Settings" : "Settings",
                    subtitle: de ? "Glass · Audio" : "Glass · audio",
                    icon: "slider.horizontal.3",
                    tint: .orange
                ) {
                    Haptics.light()
                    path.append(AppScreen.settings)
                }
            }
        }
    }

    private var footerNote: some View {
        Text(de
              ? "Tipp: Online-Server in Einstellungen · offline spielen Bots mit."
              : "Tip: set server in Settings · offline uses bots.")
            .font(.caption2)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
    }
}

// MARK: - Components

struct ModeChip: View {
    let title: String
    let icon: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(tint)
                Text(title)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(ScalePressStyle())
        .irGlass(16)
    }
}

struct StatTile: View {
    let title: String
    let value: String
    let icon: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
                .foregroundStyle(tint)
            Text(value)
                .font(.title3.weight(.bold).monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .irGlass(16)
    }
}

struct HubCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let tint: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: icon)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(tint)
                    .frame(width: 36, height: 36)
                    .background(tint.opacity(0.15), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .contentShape(Rectangle())
        }
        .buttonStyle(ScalePressStyle())
        .irGlass(18)
        .irTouchTarget(44)
    }
}

struct ScalePressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
