import SwiftUI

/// iPhone / iPad / Mac layout that respects size class and safe areas.
struct AdaptiveContentWidth: ViewModifier {
    @Environment(\.horizontalSizeClass) private var hSize

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: hSize == .regular ? 560 : .infinity)
            .frame(maxWidth: .infinity)
    }
}

struct TouchFriendlyMinHeight: ViewModifier {
    /// Apple Touch on Mac guidance ~36pt; we use 44 for primary controls (also HIG).
    var min: CGFloat = 44

    func body(content: Content) -> some View {
        content.frame(minHeight: min)
    }
}

extension View {
    func irAdaptiveWidth() -> some View {
        modifier(AdaptiveContentWidth())
    }

    func irTouchTarget(_ min: CGFloat = 44) -> some View {
        modifier(TouchFriendlyMinHeight(min: min))
    }

    /// Disable system edge gestures during gameplay (Touch on Mac / iPhone edges).
    func irExclusiveDirectTouch() -> some View {
        if #available(iOS 26.0, macOS 27.0, *) {
            return AnyView(self.directTouchSystemGesturesDisabled())
        } else {
            return AnyView(self)
        }
    }
}
