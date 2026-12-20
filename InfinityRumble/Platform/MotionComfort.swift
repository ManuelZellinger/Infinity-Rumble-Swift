import SwiftUI

/// Standard accessibility only (system Reduce Motion) — no special "nausea" mode.
enum MotionComfort {
    static var systemReduceMotion: Bool {
        #if canImport(UIKit)
        return UIAccessibility.isReduceMotionEnabled
        #else
        return false
        #endif
    }

    static func particlesAllowed(userToggle: Bool) -> Bool {
        userToggle && !systemReduceMotion
    }
}

#if os(watchOS)
import WatchKit

enum WatchComfort {
    static func lightTap() { WKInterfaceDevice.current().play(.click) }
    static func success() { WKInterfaceDevice.current().play(.success) }
}
#endif
