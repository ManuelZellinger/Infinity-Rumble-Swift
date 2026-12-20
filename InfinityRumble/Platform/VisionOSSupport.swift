import SwiftUI

#if os(visionOS)

/// visionOS entry: windowed glass home + path to play.
struct VisionRootChrome: ViewModifier {
    func body(content: Content) -> some View {
        content
            .frame(minWidth: 480, minHeight: 360)
            .glassBackgroundEffect()
    }
}

extension View {
    func irVisionChrome() -> some View {
        modifier(VisionRootChrome())
    }
}

#else

extension View {
    func irVisionChrome() -> some View { self }
}

#endif
