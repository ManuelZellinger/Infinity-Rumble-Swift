import SwiftUI

// MARK: - Flüssigeres Liquid Glass + Fallbacks

struct GlassCard<Content: View>: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    var content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        content()
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .modifier(IRGlassModifier(corner: 22, forceMaterial: reduceTransparency || appState.glassVariant == 2))
    }
}

struct IRGlassModifier: ViewModifier {
    var corner: CGFloat
    var forceMaterial: Bool
    @EnvironmentObject private var appState: AppState

    func body(content: Content) -> some View {
        if forceMaterial {
            content
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: corner, style: .continuous))
        } else if #available(iOS 26.0, macOS 26.0, visionOS 26.0, *) {
            content
                .glassEffect(glassStyle, in: RoundedRectangle(cornerRadius: corner, style: .continuous))
        } else {
            content
                .background {
                    ZStack {
                        RoundedRectangle(cornerRadius: corner, style: .continuous)
                            .fill(.ultraThinMaterial)
                        RoundedRectangle(cornerRadius: corner, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(0.14),
                                        .clear,
                                        .cyan.opacity(0.06)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                }
                .overlay(
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    .white.opacity(0.45),
                                    .cyan.opacity(0.25),
                                    .purple.opacity(0.2),
                                    .white.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.2
                        )
                )
                .shadow(color: .cyan.opacity(0.12), radius: 12, y: 4)
        }
    }

    @available(iOS 26.0, macOS 26.0, visionOS 26.0, *)
    private var glassStyle: Glass {
        switch appState.glassVariant {
        case 1: return .clear.interactive()
        default: return .regular.tint(.cyan.opacity(0.28)).interactive()
        }
    }
}

extension View {
    func irGlass(_ corner: CGFloat = 20) -> some View {
        modifier(IRGlassBridge(corner: corner))
    }
}

private struct IRGlassBridge: ViewModifier {
    var corner: CGFloat
    @EnvironmentObject private var appState: AppState
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    func body(content: Content) -> some View {
        content.modifier(IRGlassModifier(corner: corner, forceMaterial: reduceTransparency || appState.glassVariant == 2))
    }
}

struct GlassEffectContainerIfAvailable<Content: View>: View {
    var spacing: CGFloat
    @ViewBuilder var content: () -> Content

    var body: some View {
        if #available(iOS 26.0, macOS 26.0, visionOS 26.0, *) {
            GlassEffectContainer(spacing: spacing) { content() }
        } else {
            content()
        }
    }
}

enum Haptics {
    static func light() {
        #if canImport(UIKit) && !os(watchOS)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
    }
    static func medium() {
        #if canImport(UIKit) && !os(watchOS)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        #endif
    }
}
