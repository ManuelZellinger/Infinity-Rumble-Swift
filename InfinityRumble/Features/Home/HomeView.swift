import SwiftUI
import TipKit

struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @Binding var path: NavigationPath
    @Environment(\.horizontalSizeClass) private var hSize
    @Environment(\.safeAreaInsets) private var safeArea
    @State private var pulse = false
    private let playTip = PlayTip()

    var body: some View {
        ZStack {
            NeonBackground(animated: !appState.reduceMotion && appState.particles)
            ScrollView {
                VStack(spacing: 20) {
                    titleBlock
                    TipView(playTip)
                        .tipBackground(.ultraThinMaterial)
                    menuButtons
                    Text(appState.profile?.displayName ?? appState.t("Kein Account", "No account"))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 12)
                }
                .padding(.horizontal, hSize == .compact ? 16 : 28)
                .padding(.top, 24)
                .irAdaptiveWidth()
            }
            .scrollIndicators(.hidden)
        }
        .toolbar(.hidden, for: .navigationBar)
        .irHandoff(type: IRUserActivity.playType, title: "Infinity Rumble")
    }

    private var titleBlock: some View {
        VStack(spacing: 6) {
            Text("INFINITY")
                .font(.system(size: hSize == .compact ? 36 : 44, weight: .black, design: .rounded))
                .minimumScaleFactor(0.7)
                .lineLimit(1)
                .foregroundStyle(LinearGradient(colors: [.cyan, .purple, .pink], startPoint: .leading, endPoint: .trailing))
            Text("RUMBLE")
                .font(.system(size: hSize == .compact ? 24 : 28, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.92))
            Text(hSize == .compact ? "iPhone" : "iPad · Mac · Touch")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .irGlass(hSize == .compact ? 24 : 28)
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

// Safe area helper for older toolchains
private struct SafeAreaInsetsKey: EnvironmentKey {
    static let defaultValue = EdgeInsets()
}
extension EnvironmentValues {
    var safeAreaInsets: EdgeInsets {
        get { self[SafeAreaInsetsKey.self] }
        set { self[SafeAreaInsetsKey.self] = newValue }
    }
}
