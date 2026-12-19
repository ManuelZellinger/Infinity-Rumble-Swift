#if os(visionOS)
import SwiftUI

// MARK: - visionOS window + simple immersive placeholder
// Pinch / gaze interact with standard SwiftUI controls.

struct VisionHomeShell: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("INFINITY RUMBLE")
                .font(.extraLargeTitle)
            Text("visionOS")
                .foregroundStyle(.secondary)
            Text("Fenster-Modus · Pinch zum Tippen · optional Immersive später")
                .multilineTextAlignment(.center)
                .padding()
        }
        .frame(minWidth: 400, minHeight: 300)
        .glassBackgroundEffect() // visionOS system glass when available
    }
}
#endif
