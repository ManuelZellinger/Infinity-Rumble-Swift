import SwiftUI

// MARK: - Touch on Mac (macOS 27+)
// https://developer.apple.com/touch-on-mac
// Tech Talk: Bring Touch to your Mac app
//
// Standard SwiftUI controls work with touch (system maps touch → click).
// Use direct-touch-aware gestures for the arena joystick / fire button.

struct TouchAwareTapModifier: ViewModifier {
    var action: () -> Void

    func body(content: Content) -> some View {
        if #available(iOS 26.0, macOS 27.0, *) {
            // Prefer distinguishing direct touch when SDK exposes inputKinds
            content
                .onTapGesture { action() }
                .irTouchTarget(44)
        } else {
            content
                .onTapGesture { action() }
                .irTouchTarget(44)
        }
    }
}

extension View {
    func irTouchTap(_ action: @escaping () -> Void) -> some View {
        modifier(TouchAwareTapModifier(action: action))
    }
}
