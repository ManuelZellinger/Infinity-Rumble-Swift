import SwiftUI

#if os(tvOS)
/// Focus + remote: large hit targets, no joystick overlay.
enum TVOSLayout {
    static let focusScale: CGFloat = 1.08
    static let menuPadding: CGFloat = 40
}

extension View {
    func irTVFocus() -> some View {
        self.focusable(true)
            .scaleEffect(1) // system focus engine handles highlight
    }
}
#else
extension View {
    func irTVFocus() -> some View { self }
}
#endif
