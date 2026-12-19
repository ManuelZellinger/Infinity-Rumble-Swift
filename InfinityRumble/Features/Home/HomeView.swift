import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @Binding var path: NavigationPath
    @State private var pulse = false

    var body: some View {
        ZStack {
            NeonBackground(animated: !appState.reduceMotion && appState.particles)
            VStack(spacing: 24) {
                Spacer(minLength: 36)
                titleBlock
                menuButtons
                Spacer()
                Text(appState.profile?.displayName ?? appState.t("Kein Account", "No account"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 20)
            }
            .padding(.horizontal, 22)
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var titleBlock: some View {
        VStack(spacing: 6) {
            Text("INFINITY")
                .font(.system(size: 40, weight: .black, design: .rounded))
                .foregroundStyle(
                    LinearGradient(colors: [.cyan, .purple, .pink], startPoint: .leading, endPoint: .trailing)
                )
            Text("RUMBLE")
                .font(.system(size: 26, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.92))
            Text("Neon · Teams · Arena")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity)
        .irGlass(28)
        .scaleEffect(pulse && !appState.reduceMotion ? 1.02 : 1)
        .onAppear {
            guard !appState.reduceMotion else { return }
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { pulse = true }
        }
    }

    private var menuButtons: some View {
        GlassEffectContainerIfAvailable {
            VStack(spacing: 12) {
                HomeButton(title: appState.t("Spielen", "Play"), icon: "play.fill", color: .cyan) {
                    path.append(AppScreen.playSetup)
                }
                HomeButton(title: appState.t("Freunde", "Friends"), icon: "person.2.fill", color: .purple) {
                    path.append(AppScreen.friends)
                }
                HomeButton(title: appState.t("Einstellungen", "Settings"), icon: "gearshape.fill", color: .orange) {
                    path.append(AppScreen.settings)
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
                Image(systemName: icon)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(color)
                    .frame(width: 34)
                Text(title).font(.title3.weight(.semibold))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .irGlass(20)
    }
}
