import SwiftUI
import TipKit

struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @Binding var path: NavigationPath
    @Environment(\.horizontalSizeClass) private var hSize
    @State private var pulse = false
    private let playTip = PlayTip()

    var body: some View {
        ZStack {
            NeonBackground(animated: !appState.reduceMotion && appState.particles)
            ScrollView {
                VStack(spacing: 16) {
                    profileCard
                    titleBlock
                    TipView(playTip)
                        .tipBackground(.ultraThinMaterial)
                    menuButtons
                }
                .padding(.horizontal, hSize == .compact ? 16 : 28)
                .padding(.top, 16)
                .padding(.bottom, 24)
                .irAdaptiveWidth()
            }
            .scrollIndicators(.hidden)
        }
        .toolbar(.hidden, for: .navigationBar)
        .irHandoff(type: IRUserActivity.playType, title: "Infinity Rumble")
    }

    /// Profil: Bild · Name · ID · Farbkübel
    private var profileCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [.cyan, .purple], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 56, height: 56)
                Text(avatarLetter)
                    .font(.title.bold())
                    .foregroundStyle(.white)
            }
            .overlay(Circle().strokeBorder(.white.opacity(0.4), lineWidth: 2))

            VStack(alignment: .leading, spacing: 4) {
                Text(appState.profile?.displayName ?? appState.t("Gast", "Guest"))
                    .font(.headline)
                    .lineLimit(1)
                Text("ID \(appState.playerID)")
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
            }
            Spacer()
            // Farbkübel
            HStack(spacing: 6) {
                Image(systemName: "paintbucket.fill")
                    .font(.title3)
                    .foregroundStyle(
                        LinearGradient(colors: [.pink, .orange, .yellow], startPoint: .top, endPoint: .bottom)
                    )
                Text("\(appState.paintBuckets)")
                    .font(.title3.weight(.bold).monospacedDigit())
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .irGlass(14)
        }
        .padding(14)
        .irGlass(22)
    }

    private var avatarLetter: String {
        let n = appState.profile?.displayName ?? "?"
        return String(n.prefix(1)).uppercased()
    }

    private var titleBlock: some View {
        VStack(spacing: 6) {
            Text("INFINITY")
                .font(.system(size: hSize == .compact ? 34 : 42, weight: .black, design: .rounded))
                .minimumScaleFactor(0.7)
                .lineLimit(1)
                .foregroundStyle(LinearGradient(colors: [.cyan, .purple, .pink], startPoint: .leading, endPoint: .trailing))
            Text("RUMBLE")
                .font(.system(size: hSize == .compact ? 22 : 26, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.92))
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .irGlass(hSize == .compact ? 22 : 26)
        .scaleEffect(pulse && !appState.reduceMotion ? 1.015 : 1)
        .onAppear {
            guard !appState.reduceMotion else { return }
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { pulse = true }
        }
    }

    private var menuButtons: some View {
        GlassEffectContainerIfAvailable(spacing: 40) {
            VStack(spacing: 12) {
                HomeButton(title: appState.t("Spielen", "Play"), icon: "play.fill", color: .cyan) {
                    Haptics.light(); path.append(AppScreen.playSetup)
                }
                HomeButton(title: appState.t("Freunde", "Friends"), icon: "person.2.fill", color: .purple) {
                    Haptics.light(); path.append(AppScreen.friends)
                }
                HomeButton(title: appState.t("Einstellungen", "Settings"), icon: "gearshape.fill", color: .orange) {
                    Haptics.light(); path.append(AppScreen.settings)
                }
            }
        }
    }
}

struct HomeButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon).font(.title2.weight(.semibold)).foregroundStyle(color).frame(width: 34)
                Text(title).font(.title3.weight(.semibold))
                Spacer()
                Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .irGlass(20)
        .irTouchTarget(48)
    }
}
