import SwiftUI

/// Applies Apple Liquid Glass when available (iOS 26+).
/// Falls back to Material on older systems.
///
/// Important: Apple does not provide a continuous transparency / blur-strength
/// slider for system Liquid Glass. Only style variants + tint + interactive.
struct IRGlassModifier: ViewModifier {
    @EnvironmentObject private var appState: AppState
    var shape: AnyShape = AnyShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    var forceInteractive: Bool? = nil

    func body(content: Content) -> some View {
        Group {
            if #available(iOS 26.0, macOS 26.0, *) {
                content
                    .modifier(NativeLiquidGlass(
                        style: appState.glassStyle,
                        interactive: forceInteractive ?? appState.glassInteractive,
                        tint: appState.glassTintEnabled ? appState.accent : nil,
                        shape: shape
                    ))
            } else {
                content
                    .background(.ultraThinMaterial, in: shape)
                    .overlay(shape.strokeBorder(.white.opacity(0.22), lineWidth: 1))
            }
        }
    }
}

@available(iOS 26.0, macOS 26.0, *)
private struct NativeLiquidGlass: ViewModifier {
    let style: LiquidGlassStyle
    let interactive: Bool
    let tint: Color?
    let shape: AnyShape

    func body(content: Content) -> some View {
        switch style {
        case .off:
            content
                .background(.ultraThinMaterial, in: shape)
        case .regular:
            apply(content, base: .regular)
        case .clear:
            apply(content, base: .clear)
        }
    }

    @ViewBuilder
    private func apply(_ content: Content, base: Glass) -> some View {
        var g = base
        if let tint { g = g.tint(tint) }
        if interactive { g = g.interactive() }
        content.glassEffect(g, in: shape)
    }
}

extension View {
    func irGlass(cornerRadius: CGFloat = 22) -> some View {
        modifier(IRGlassModifier(shape: AnyShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))))
    }

    func irGlassCapsule() -> some View {
        modifier(IRGlassModifier(shape: AnyShape(Capsule())))
    }
}

/// Glass card used across menus
struct GlassCard<Content: View>: View {
    @ViewBuilder var content: () -> Content
    var body: some View {
        content()
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .irGlass(cornerRadius: 24)
    }
}
