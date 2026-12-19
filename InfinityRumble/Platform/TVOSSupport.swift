#if os(tvOS)
import SwiftUI

// MARK: - tvOS focus & remote
// Siri Remote: swipe = move focus / drag equivalent, click = select/fire

struct TVPlayShell: View {
    @State private var focusedFire = true
    var onMove: (CGFloat, CGFloat) -> Void
    var onFire: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Text("Infinity Rumble")
                .font(.largeTitle.bold())
            Text("Siri Remote · Controller")
                .foregroundStyle(.secondary)
            Button("Schießen") { onFire() }
                .buttonStyle(.borderedProminent)
                .focused($focusedFire)
            Text("D-Pad / Wischen zum Bewegen — in der Arena über Game Controller Axes binden")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
#endif
