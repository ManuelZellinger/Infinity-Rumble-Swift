import SwiftUI

/// iPhone, iPad, Mac (Touch), große/schmale Screens, Fold-ähnliche Höhen.
enum IRLayout {
    static func horizontalPadding(_ size: CGSize) -> CGFloat {
        if size.width > 1000 { return 32 }
        if size.width > 700 { return 24 }
        if size.width < 360 { return 10 } // schmal / Flip cover
        return 16
    }

    static func columns(for width: CGFloat) -> [GridItem] {
        if width > 900 {
            return [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
        }
        if width > 500 {
            return [GridItem(.flexible()), GridItem(.flexible())]
        }
        return [GridItem(.flexible())]
    }

    /// Joystick base size scales with shorter screen edge (Flip / SE / Mac window)
    static func joystickBase(for size: CGSize, userScale: CGFloat) -> CGFloat {
        let edge = min(size.width, size.height)
        let base = max(88, min(130, edge * 0.22))
        return base * userScale
    }
}

struct AdaptiveHubGrid<Content: View>: View {
    @ViewBuilder var content: () -> Content
    var body: some View {
        GeometryReader { geo in
            let cols = IRLayout.columns(for: geo.size.width)
            LazyVGrid(columns: cols, spacing: 12) {
                content()
            }
            .padding(.horizontal, IRLayout.horizontalPadding(geo.size))
        }
        .frame(minHeight: 120)
    }
}
