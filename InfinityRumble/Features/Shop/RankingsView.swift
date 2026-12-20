import SwiftUI

struct RankingsView: View {
    @EnvironmentObject private var appState: AppState
    private var de: Bool { appState.language == "de" }

    private var rows: [(String, Int, Bool)] {
        var list: [(String, Int, Bool)] = [(
            appState.profile?.displayName ?? "Du",
            appState.paintBuckets,
            false
        )]
        let bots = ["NeonFox", "CubePunch", "PixelKai", "GlowBear", "VoidNova"]
        for (i, b) in bots.enumerated() {
            list.append((b, max(0, appState.paintBuckets + (3 - i) * 7 - 5), true))
        }
        return list.sorted { $0.1 > $1.1 }
    }

    var body: some View {
        ZStack {
            NeonBackground(animated: false)
            List {
                Section(de ? "Farbkübel-Rangliste" : "Bucket rankings") {
                    ForEach(Array(rows.enumerated()), id: \.offset) { idx, row in
                        HStack {
                            Text("\(idx + 1)")
                                .font(.headline.monospacedDigit())
                                .frame(width: 28)
                                .foregroundStyle(idx == 0 ? .yellow : .primary)
                            Text(row.0)
                            if row.2 {
                                Text("BOT").font(.caption2.weight(.bold))
                                    .padding(.horizontal, 6).padding(.vertical, 2)
                                    .background(.orange.opacity(0.25), in: Capsule())
                            }
                            Spacer()
                            Label("\(row.1)", systemImage: "paintbucket.fill")
                                .font(.subheadline.monospacedDigit())
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
        }
        .navigationTitle(de ? "Rangliste" : "Rankings")
    }
}
