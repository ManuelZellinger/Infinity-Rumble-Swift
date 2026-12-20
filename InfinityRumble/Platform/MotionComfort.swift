import SwiftUI

#if canImport(CoreMotion)
import CoreMotion
#endif

/// Motion comfort — reduces nausea (Vision / fast camera) & respects system Reduce Motion.
enum MotionComfort {
    static var systemReduceMotion: Bool {
        #if canImport(UIKit)
        return UIAccessibility.isReduceMotionEnabled
        #else
        return false
        #endif
    }

    /// Camera follow damping: higher = calmer (less “Kopfweh”).
    static func cameraLerp(base: CGFloat, comfort: Bool) -> CGFloat {
        comfort || systemReduceMotion ? min(base, 0.08) : base
    }

    static func particlesAllowed(userToggle: Bool) -> Bool {
        userToggle && !systemReduceMotion
    }
}

#if os(watchOS)
import WatchKit

/// watchOS haptics + crown comfort
enum WatchComfort {
    static func lightTap() {
        WKInterfaceDevice.current().play(.click)
    }
    static func success() {
        WKInterfaceDevice.current().play(.success)
    }
    static func caution() {
        WKInterfaceDevice.current().play(.retry)
    }
}
#endif
