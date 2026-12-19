import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @Binding var path: NavigationPath
    @State private var pulse = false

    var body: some View {
        ZStack {
            NeonBackground(animated: !appState.reduceMotion && appState.particles)
            VStack(spacing: 28) {
                Spacer(minLength: 40)
                titleBlock
                menuButtons
                Spacer()
                footer
            }
            .padding(.horizontal, 24)
        }
        .navigationBarHidden(true)
    }

    private var titleBlock: some View {
        VStack(spacing: 8) {
            Text("INFINITY")
                .font(.system(size: 42, weight: .black, design: .rounded))
                .foregroundStyle(
                    LinearGradient(colors: [.cyan, .purple, .pink], startPoint: .leading, endPoint: .trailing)
                )
            Text("RUMBLE")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))
            Text(appState.language == "de" ? "Neon · Teams · Arena" : "Neon · Teams · Arena")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
        .irGlass(cornerRadius: 28)
        .scaleEffect(pulse ? 1.02 : 1.0)
        .onAppear {
            guard !appState.reduceMotion else { return }
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }

    private var menuButtons: some View {
        GlassEffectContainerIfAvailable {
            VStack(spacing: 14) {
                HomeButton(title: t("Spielen", "Play"), systemImage: "play.fill", color: .cyan) {
                    path.append(AppScreen.playSetup)
                }
                HomeButton(title: t("Freunde", "Friends"), systemImage: "person.2.fill", color: .purple) {
                    path.append(AppScreen.friends)
                }
                HomeButton(title: t("Einstellungen", "Settings"), systemImage: "gearshape.fill", color: .orange) {
                    path.append(AppScreen.settings)
                }
            }
        }
    }

    private var footer: some View {
        Text(appState.profile?.displayName ?? (appState.language == "de" ? "Kein Account" : "No account"))
            .font(.footnote)
            .foregroundStyle(.secondary)
            .padding(.bottom, 24)
    }

    private func t(_ de: String, _ en: String) -> String {
        appState.language == "de" ? de : en
    }
}

struct HomeButton: View {
    let title: String
    let systemImage: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: systemImage)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(color)
                    .frame(width: 36)
                Text(title)
                    .font(.title3.weight(.semibold))
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 18)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .irGlass(cornerRadius: 20)
    }
}

/// Uses GlassEffectContainer on iOS 26+, otherwise plain Group
struct GlassEffectContainerIfAvailable<Content: View>: View {
    @ViewBuilder var content: () -> Content
    var body: some View {
        if #available(iOS 26.0, macOS 26.0, *) {
            GlassEffectContainer { content() }
        } else {
            content()
        }
    }
}

struct NeonBackground: View {
    var animated: Bool
    @State private var phase: CGFloat = 0

    var body: some View {
        TimelineView(.animation(minimumInterval: animated ? 1/30 : 10, paused: !animated)) { timeline in
            Canvas { ctx, size in
                let t = animated ? timeline.date.timeIntervalSinceReferenceDate : 0
                let colors: [Color] = [.cyan, .purple, .pink, .blue, .mint, .orange]
                for i in 0..<18 {
                    let x = size.width * (0.15 + 0.7 * abs(sin(t * 0.15 + Double(i))))
                    let y = size.height * (0.1 + 0.8 * abs(cos(t * 0.12 + Double(i) * 0.7)))
                    let r = 40 + CGFloat(i % 5) * 18
                    let rect = CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
                    ctx.fill(Path(ellipseIn: rect), with: .color(colors[i % colors.count].opacity(0.18)))
                }
            }
            .blur(radius: 28)
            .background(Color.black)
            .ignoresSafeArea()
        }
    }
}
