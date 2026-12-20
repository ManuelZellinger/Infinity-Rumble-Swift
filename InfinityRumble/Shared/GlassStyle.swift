import SwiftUI

// MARK: - Liquid Glass (Apple-first, physical & correct on iOS 26+)
// Uses glassEffect / GlassEffectContainer when available.
// Older OS: ultraThinMaterial + specular gradient + chromatic rim (approximation).

enum IRGlassPreset: Int, CaseIterable, Identifiable {
    case regular = 0
    case clear = 1
    case off = 2
    var id: Int { rawValue }
    func label(_ de: Bool) -> String {
        switch self {
        case .regular: return de ? "Regular" : "Regular"
        case .clear: return de ? "Clear" : "Clear"
        case .off: return de ? "Aus / Material" : "Off / Material"
        }
    }
}

struct GlassCard<Content: View>: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    var content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        content()
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .modifier(IRGlassModifier(
                corner: 22,
                forceMaterial: reduceTransparency || appState.glassVariant == IRGlassPreset.off.rawValue
            ))
    }
}

struct IRGlassModifier: ViewModifier {
    var corner: CGFloat
    var forceMaterial: Bool
    @EnvironmentObject private var appState: AppState

    func body(content: Content) -> some View {
        Group {
            if forceMaterial {
                content
                    .background(.ultraThinMaterial, in: shape)
            } else if #available(iOS 26.0, macOS 26.0, visionOS 26.0, tvOS 26.0, *) {
                content
                    .glassEffect(nativeGlass, in: shape)
            } else {
                content
                    .background { physicalFallbackBackground }
                    .overlay { physicalRim }
                    .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
                    .shadow(color: .cyan.opacity(0.1), radius: 8, y: 2)
            }
        }
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner, style: .continuous)
    }

    @available(iOS 26.0, macOS 26.0, visionOS 26.0, tvOS 26.0, *)
    private var nativeGlass: Glass {
        switch appState.glassVariant {
        case IRGlassPreset.clear.rawValue:
            return .clear.interactive()
        default:
            // Regular + subtle cyan tint + interactive (press refraction)
            return .regular.tint(Color.cyan.opacity(0.22)).interactive()
        }
    }

    /// Physically motivated fallback: base material, fresnel-ish edge, top specular
    @ViewBuilder
    private var physicalFallbackBackground: some View {
        ZStack {
            shape.fill(.ultraThinMaterial)
            // Top-lit specular (glass catching light from above)
            shape.fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.22),
                        Color.white.opacity(0.05),
                        Color.clear,
                        Color.cyan.opacity(0.04)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            // Soft inner refraction tint
            shape.fill(
                RadialGradient(
                    colors: [Color.cyan.opacity(0.07), .clear],
                    center: .topLeading,
                    startRadius: 0,
                    endRadius: 180
                )
            )
        }
    }

    private var physicalRim: some View {
        shape.strokeBorder(
            AngularGradient(
                colors: [
                    .white.opacity(0.55),
                    .cyan.opacity(0.35),
                    .purple.opacity(0.25),
                    .pink.opacity(0.2),
                    .white.opacity(0.35),
                    .cyan.opacity(0.3),
                    .white.opacity(0.55)
                ],
                center: .center
            ),
            lineWidth: 1.15
        )
    }
}

extension View {
    func irGlass(_ corner: CGFloat = 20) -> some View {
        modifier(IRGlassBridge(corner: corner))
    }

    /// Larger interactive glass control (buttons)
    func irGlassButton(_ corner: CGFloat = 18) -> some View {
        modifier(IRGlassBridge(corner: corner))
    }
}

private struct IRGlassBridge: ViewModifier {
    var corner: CGFloat
    @EnvironmentObject private var appState: AppState
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    func body(content: Content) -> some View {
        content.modifier(IRGlassModifier(
            corner: corner,
            forceMaterial: reduceTransparency || appState.glassVariant == IRGlassPreset.off.rawValue
        ))
    }
}

struct GlassEffectContainerIfAvailable<Content: View>: View {
    var spacing: CGFloat
    @ViewBuilder var content: () -> Content

    var body: some View {
        if #available(iOS 26.0, macOS 26.0, visionOS 26.0, tvOS 26.0, *) {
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
