import SwiftUI

/// Apple Liquid Glass (iOS 26+) via official `glassEffect` / `Glass` / `GlassEffectContainer`.
/// Documented: https://developer.apple.com/documentation/swiftui/view/glasseffect(_:in:)
struct IRGlassModifier: ViewModifier {
    @EnvironmentObject private var appState: AppState
    var cornerRadius: CGFloat = 22

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        Group {
            if appState.reduceTransparency {
                content
                    .background(Color(.secondarySystemBackground), in: shape)
                    .overlay(shape.strokeBorder(Color.primary.opacity(0.12), lineWidth: 1))
            } else if #available(iOS 26.0, macOS 26.0, *) {
                content.modifier(NativeLiquidGlass(
                    style: appState.glassStyle,
                    interactive: appState.glassInteractive,
                    tint: appState.glassTintEnabled ? appState.accent : nil,
                    cornerRadius: cornerRadius
                ))
            } else {
                // Pre-iOS 26 approximation using Material (not true Liquid Glass)
                content
                    .background(.ultraThinMaterial, in: shape)
                    .overlay(
                        shape.strokeBorder(
                            LinearGradient(
                                colors: [
                                    .white.opacity(0.4),
                                    .cyan.opacity(0.25),
                                    .purple.opacity(0.2),
                                    .white.opacity(0.15)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                    )
            }
        }
    }
}

@available(iOS 26.0, macOS 26.0, *)
private struct NativeLiquidGlass: ViewModifier {
    let style: LiquidGlassStyle
    let interactive: Bool
    let tint: Color?
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        switch style {
        case .off:
            content.background(.ultraThinMaterial, in: shape)
        case .regular:
            apply(content, base: .regular, shape: shape)
        case .clear:
            apply(content, base: .clear, shape: shape)
        }
    }

    @ViewBuilder
    private func apply(_ content: Content, base: Glass, shape: RoundedRectangle) -> some View {
        var g = base
        if let tint { g = g.tint(tint) }
        if interactive { g = g.interactive() }
        content.glassEffect(g, in: shape)
    }
}

extension View {
    func irGlass(_ radius: CGFloat = 22) -> some View {
        modifier(IRGlassModifier(cornerRadius: radius))
    }
}

struct GlassCard<Content: View>: View {
    var radius: CGFloat = 24
    @ViewBuilder var content: () -> Content
    var body: some View {
        content()
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .irGlass(radius)
    }
}

struct GlassEffectContainerIfAvailable<Content: View>: View {
    var spacing: CGFloat? = nil
    @ViewBuilder var content: () -> Content
    var body: some View {
        if #available(iOS 26.0, macOS 26.0, *) {
            if let spacing {
                GlassEffectContainer(spacing: spacing) { content() }
            } else {
                GlassEffectContainer { content() }
            }
        } else {
            content()
        }
    }
}
