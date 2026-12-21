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
            .scaleEffect(configuration.isPressed ? 1.045 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.68), value: configuration.isPressed)
    }
}

extension View {
    func irGlass(_ radius: CGFloat = 18) -> some View {
        modifier(IRLiquidGlassModifier(radius: radius))
    }
    func irTouchTarget(_ min: CGFloat) -> some View { frame(minHeight: min) }
    func irAdaptiveWidth() -> some View {
        frame(maxWidth: 720).frame(maxWidth: .infinity)
    }
}

/// Physically inspired liquid glass: blur base, Fresnel rim, chromatic edge, specular, refraction tint.
struct IRLiquidGlassModifier: ViewModifier {
    var radius: CGFloat
    @EnvironmentObject private var appState: AppState

    private var edgeOpacity: Double {
        switch appState.glassVariant {
        case IRGlassPreset.clear.rawValue: return 0.4
        case IRGlassPreset.interactive.rawValue: return 0.78
        default: return 0.6
        }
    }
    private var materialOpacity: Double {
        appState.glassVariant == IRGlassPreset.clear.rawValue ? 0.5 : 1.0
    }

    func body(content: Content) -> some View {
        content
            .background {
                ZStack {
                    // Diffuse glass substrate
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .opacity(materialOpacity)

                    // Inner soft fill (thickness)
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.14),
                                    Color.white.opacity(0.03),
                                    Color.cyan.opacity(0.04)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    // Chromatic / rainbow edge (dispersion)
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .strokeBorder(
                            AngularGradient(
                                colors: [
                                    Color.cyan.opacity(edgeOpacity),
                                    Color.white.opacity(0.55),
                                    Color.purple.opacity(edgeOpacity * 0.9),
                                    Color.pink.opacity(0.35),
                                    Color.blue.opacity(0.4),
                                    Color.cyan.opacity(edgeOpacity)
                                ],
                                center: .center
                            ),
                            lineWidth: 1.35
                        )

                    // Fresnel-like top specular band
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.38),
                                    Color.white.opacity(0.08),
                                    Color.clear
                                ],
                                startPoint: .top,
                                endPoint: UnitPoint(x: 0.5, y: 0.45)
                            )
                        )
                        .padding(1.5)

                    // Bottom refraction / caustic tint
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.clear,
                                    Color.cyan.opacity(0.07),
                                    Color.purple.opacity(0.05)
                                ],
                                startPoint: .center,
                                endPoint: .bottom
                            )
                        )
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            // Contact shadow + glow (environment light)
            .shadow(color: .black.opacity(0.32), radius: 16, y: 8)
            .shadow(color: .cyan.opacity(0.12), radius: 4, y: 0)
            .shadow(color: .white.opacity(0.06), radius: 1, y: -1)
    }
}
