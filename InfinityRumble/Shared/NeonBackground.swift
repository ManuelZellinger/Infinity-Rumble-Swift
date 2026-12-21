import SwiftUI

/// Home-only flowing neon — reduces motion respects accessibility.
struct NeonBackground: View {
    var animated: Bool = true
    @State private var phase: CGFloat = 0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if animated {
                TimelineView(.animation(minimumInterval: 1 / 60)) { timeline in
                    Canvas { ctx, size in
                        let t = timeline.date.timeIntervalSinceReferenceDate
                        for i in 0..<7 {
                            let fi = CGFloat(i)
                            let x = size.width * (0.15 + 0.12 * fi + 0.08 * sin(t * 0.4 + fi))
                            let y = size.height * (0.2 + 0.1 * cos(t * 0.35 + fi * 0.7))
                            let r = 90 + 40 * sin(t * 0.5 + fi)
                            let col: Color = [Color.cyan, .purple, .pink, .blue, .mint, .indigo, .orange][i % 7]
                            let rect = CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
                            ctx.fill(Path(ellipseIn: rect), with: .color(col.opacity(0.14)))
                        }
                    }
                    .blur(radius: 36)
                    .ignoresSafeArea()
                }
            } else {
                LinearGradient(
                    colors: [Color.cyan.opacity(0.15), Color.purple.opacity(0.12), .black],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            }
        }
    }
}
