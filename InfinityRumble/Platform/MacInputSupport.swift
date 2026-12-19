import SwiftUI

// MARK: - Mac / iPad keyboard + pointer
// WASD move, Space fire, arrow keys optional.

struct KeyboardGameControls: ViewModifier {
    var onMove: (CGFloat, CGFloat) -> Void
    var onFire: () -> Void

    func body(content: Content) -> some View {
        content
            .focusable()
            .onKeyPress(keys: [.init("w")]) { _ in onMove(0, 1); return .handled }
            .onKeyPress(keys: [.init("s")]) { _ in onMove(0, -1); return .handled }
            .onKeyPress(keys: [.init("a")]) { _ in onMove(-1, 0); return .handled }
            .onKeyPress(keys: [.init("d")]) { _ in onMove(1, 0); return .handled }
            .onKeyPress(.space) { onFire(); return .handled }
    }
}

extension View {
    func irKeyboardControls(onMove: @escaping (CGFloat, CGFloat) -> Void, onFire: @escaping () -> Void) -> some View {
        modifier(KeyboardGameControls(onMove: onMove, onFire: onFire))
    }
}
