import SwiftUI

/// Lightweight neon ambient — fewer blobs when static, capped cost when animated.
struct NeonBackground: View {
    var animated: Bool

    var body: some View {
        ZStack {
            Color.black
            if animated {
                TimelineView(.animation(minimumInterval: 1 / 20, paused: false)) { timeline in
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    Canvas { ctx, size in
                        let palette: [Color] = [.cyan, .purple, .pink, .blue, .mint]
                        // 12 blobs instead of 24 — faster
                        for i in 0..<12 {
                            let x = size.width * CGFloat(0.08 + 0.84 * abs(sin(t * 0.11 + Double(i) * 0.55)))
                            let y = size.height * CGFloat(0.06 + 0.88 * abs(cos(t * 0.09 + Double(i) * 0.71)))
                            let r = 28 + CGFloat(i % 5) * 14
                            ctx.fill(
                                Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                                with: .color(palette[i % palette.count].opacity(0.14))
                            )
                        }
                    }
                    .blur(radius: 24)
                }
            } else {
                // Static gradient — zero continuous work
                LinearGradient(
                    colors: [
                        Color.cyan.opacity(0.12),
                        Color.black,
                        Color.purple.opacity(0.14)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        }
        .ignoresSafeArea()
    }
}
