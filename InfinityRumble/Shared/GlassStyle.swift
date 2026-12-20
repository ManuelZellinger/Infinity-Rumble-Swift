import SwiftUI

enum IRGlassPreset: String, CaseIterable, Identifiable {
    case regular, clear, interactive
    var id: String { rawValue }
    func label(_ de: Bool) -> String {
        switch self {
        case .regular: return de ? "Standard" : "Regular"
        case .clear: return de ? "Klar" : "Clear"
        case .interactive: return de ? "Interaktiv" : "Interactive"
        }
    }
}

struct GlassCard<Content: View>: View {
    @ViewBuilder var content: () -> Content
    var body: some View {
        content()
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .irGlass(18)
    }
}

extension View {
    /// Multi-layer liquid glass: refraction rim, specular, soft depth.
    func irGlass(_ radius: CGFloat = 18) -> some View {
        modifier(IRLiquidGlassModifier(radius: radius))
    }

    func irTouchTarget(_ min: CGFloat) -> some View {
        frame(minHeight: min)
    }

    func irAdaptiveWidth() -> some View {
        frame(maxWidth: 720)
        .frame(maxWidth: .infinity)
    }
}

struct IRLiquidGlassModifier: ViewModifier {
    var radius: CGFloat
    @EnvironmentObject private var appState: AppState

    func body(content: Content) -> some View {
        content
            .background {
                ZStack {
                    // Base blur plate
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(.ultraThinMaterial)
                    // Chromatic edge (light refraction hint)
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.cyan.opacity(0.55),
                                    Color.white.opacity(0.35),
                                    Color.purple.opacity(0.45),
                                    Color.pink.opacity(0.25)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.2
                        )
                    // Specular highlight band
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.22),
                                    Color.white.opacity(0.04),
                                    Color.clear
                                ],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                        .padding(1)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .shadow(color: .black.opacity(0.28), radius: 12, y: 6)
            .shadow(color: .cyan.opacity(0.08), radius: 2, y: 0)
    }
}

#if os(iOS) || os(macOS) || os(tvOS)
struct GlassEffectContainerIfAvailable<Content: View>: View {
    var spacing: CGFloat = 24
    @ViewBuilder var content: () -> Content
    var body: some View { content() }
}
#else
struct GlassEffectContainerIfAvailable<Content: View>: View {
    var spacing: CGFloat = 24
    @ViewBuilder var content: () -> Content
    var body: some View { content() }
}
#endif
