import SwiftUI

/// visionOS UI chrome only. Full 3D arena → repo Infinity-Rumble-Vision.
extension View {
    @ViewBuilder
    func irVisionChrome() -> some View {
        #if os(visionOS)
        self.glassBackgroundEffect()
        #else
        self
        #endif
    }
}
