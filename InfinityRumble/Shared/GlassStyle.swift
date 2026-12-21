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

struct ScalePressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 1.04 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

extension View {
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

    private var edgeOpacity: Double {
        switch appState.glassVariant {
        case IRGlassPreset.clear.rawValue: return 0.35
        case IRGlassPreset.interactive.rawValue: return 0.7
        default: return 0.55
        }
    }

    private var materialOpacity: Double {
        switch appState.glassVariant {
        case IRGlassPreset.clear.rawValue: return 0.55
        default: return 1.0
        }
    }

    func body(content: Content) -> some View {
        content
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .opacity(materialOpacity)
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.cyan.opacity(edgeOpacity),
                                    Color.white.opacity(0.4),
                                    Color.purple.opacity(edgeOpacity * 0.85),
                                    Color.pink.opacity(0.3)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.25
                        )
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.28),
                                    Color.white.opacity(0.06),
                                    Color.clear
                                ],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                        .padding(1)
                    // Bottom refraction tint
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.clear, Color.cyan.opacity(0.06)],
                                startPoint: .center,
                                endPoint: .bottom
                            )
                        )
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .shadow(color: .black.opacity(0.3), radius: 14, y: 7)
            .shadow(color: .cyan.opacity(0.1), radius: 3, y: 0)
    }
}
