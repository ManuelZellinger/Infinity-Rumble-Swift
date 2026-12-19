import SwiftUI

struct NeonBackground: View {
    var animated: Bool

    var body: some View {
        TimelineView(.animation(minimumInterval: animated ? 1 / 30 : 60, paused: !animated)) { timeline in
            Canvas { ctx, size in
                let t = animated ? timeline.date.timeIntervalSinceReferenceDate : 0
                let palette: [Color] = [.cyan, .purple, .pink, .blue, .mint, .orange, .indigo]
                for i in 0..<22 {
                    let x = size.width * CGFloat(0.08 + 0.84 * abs(sin(t * 0.14 + Double(i) * 0.55)))
                    let y = size.height * CGFloat(0.06 + 0.88 * abs(cos(t * 0.11 + Double(i) * 0.73)))
                    let r = 28 + CGFloat(i % 6) * 14
                    var path = Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
                    ctx.fill(path, with: .color(palette[i % palette.count].opacity(0.14)))
                }
            }
            .blur(radius: 26)
            .background(Color.black)
            .ignoresSafeArea()
        }
    }
}
