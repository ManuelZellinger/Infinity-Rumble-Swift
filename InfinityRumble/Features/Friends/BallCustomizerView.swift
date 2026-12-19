import SwiftUI

struct BallCustomizerView: View {
    @EnvironmentObject private var appState: AppState
    @State private var face = 0
    @State private var pattern = 0

    var body: some View {
        ZStack {
            Color.black.opacity(0.93).ignoresSafeArea()
            VStack(spacing: 20) {
                BallPreview(face: face, pattern: pattern, teamColor: .cyan)
                    .frame(width: 140, height: 140)
                Text(appState.t("Teamfarbe ist fixed — nur Gesicht & Muster", "Team color is fixed — face & pattern only"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                GlassCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Face \(face)").font(.headline)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(0..<appState.faceCount, id: \.self) { i in
                                    Button {
                                        face = i
                                    } label: {
                                        BallPreview(face: i, pattern: pattern, teamColor: .cyan)
                                            .frame(width: 52, height: 52)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(face == i ? Color.cyan : .clear, lineWidth: 2)
                                            )
                                    }
                                }
                            }
                        }
                        Text("Pattern \(pattern)").font(.headline)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(0..<appState.patternCount, id: \.self) { i in
                                    Button {
                                        pattern = i
                                    } label: {
                                        BallPreview(face: face, pattern: i, teamColor: .purple)
                                            .frame(width: 52, height: 52)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .stroke(pattern == i ? Color.purple : .clear, lineWidth: 2)
                                            )
                                    }
                                }
                            }
                        }
                    }
                }

                Button(appState.t("Speichern", "Save")) {
                    if var p = appState.profile {
                        p.faceId = face
                        p.patternId = pattern
                        appState.profile = p
                        appState.save()
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.cyan)
                Spacer()
            }
            .padding(20)
        }
        .navigationTitle(appState.t("Kugel anpassen", "Customize ball"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            face = appState.profile?.faceId ?? 0
            pattern = appState.profile?.patternId ?? 0
        }
    }
}

struct BallPreview: View {
    var face: Int
    var pattern: Int
    var teamColor: Color

    var body: some View {
        Canvas { ctx, size in
            let r = min(size.width, size.height) / 2
            let c = CGPoint(x: size.width / 2, y: size.height / 2)
            let circle = Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2))
            ctx.fill(circle, with: .color(teamColor.opacity(0.9)))
            // pattern rings
            for i in 0..<(pattern % 4 + 1) {
                var ring = Path()
                ring.addEllipse(in: CGRect(x: c.x - r * 0.3 * CGFloat(i + 1),
                                           y: c.y - r * 0.3 * CGFloat(i + 1),
                                           width: r * 0.6 * CGFloat(i + 1),
                                           height: r * 0.6 * CGFloat(i + 1)))
                ctx.stroke(ring, with: .color(.white.opacity(0.25)), lineWidth: 1.5)
            }
            // face dots
            let eyeY = c.y - r * 0.2
            let eyeOff = r * (0.22 + CGFloat(face % 3) * 0.04)
            ctx.fill(Path(ellipseIn: CGRect(x: c.x - eyeOff - 3, y: eyeY - 3, width: 6, height: 6)), with: .color(.black))
            ctx.fill(Path(ellipseIn: CGRect(x: c.x + eyeOff - 3, y: eyeY - 3, width: 6, height: 6)), with: .color(.black))
            if face % 2 == 0 {
                var smile = Path()
                smile.addArc(center: CGPoint(x: c.x, y: c.y + r * 0.05),
                             radius: r * 0.28,
                             startAngle: .degrees(20),
                             endAngle: .degrees(160),
                             clockwise: false)
                ctx.stroke(smile, with: .color(.black.opacity(0.8)), lineWidth: 2)
            }
            // highlight
            ctx.fill(Path(ellipseIn: CGRect(x: c.x - r * 0.45, y: c.y - r * 0.55, width: r * 0.35, height: r * 0.25)),
                     with: .color(.white.opacity(0.35)))
        }
    }
}
