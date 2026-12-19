import SwiftUI

struct NeonBackground: View {
    var animated: Bool

    var body: some View {
        TimelineView(.animation(minimumInterval: animated ? 1 / 30 : 60, paused: !animated)) { timeline in
            Canvas { ctx, size in
                let t = animated ? timeline.date.timeIntervalSinceReferenceDate : 0
                let palette: [Color] = [.cyan, .purple, .pink, .blue, .mint, .orange, .indigo]
                for i in 0..<24 {
                    let x = size.width * CGFloat(0.06 + 0.88 * abs(sin(t * 0.13 + Double(i) * 0.51)))
                    let y = size.height * CGFloat(0.05 + 0.9 * abs(cos(t * 0.1 + Double(i) * 0.67)))
                    let r = 24 + CGFloat(i % 7) * 12
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                        with: .color(palette[i % palette.count].opacity(0.13))
                    )
                }
            }
            .blur(radius: 28)
            .background(Color.black)
            .ignoresSafeArea()
        }
    }
}
