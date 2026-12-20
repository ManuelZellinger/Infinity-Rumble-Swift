import SwiftUI

struct ResultsView: View {
    let results: MatchResults
    let localPaintTotal: Int
    var language: String = "de"
    var onDone: () -> Void

    private var de: Bool { language == "de" }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(results.mode.displayDE)
                            .font(.headline)
                        Text(de ? "Dauer: \(results.durationSeconds)s" : "Duration: \(results.durationSeconds)s")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }

                Section(de ? "Platzierung" : "Standings") {
                    ForEach(results.sorted) { row in
                        HStack(spacing: 12) {
                            Text("\(row.place)")
                                .font(.title3.weight(.black).monospacedDigit())
                                .foregroundStyle(row.place == 1 ? .yellow : .primary)
                                .frame(width: 28)

                            Circle()
                                .fill(Color(hex: row.colorHex) ?? .purple)
                                .frame(width: 14, height: 14)
                                .shadow(color: (Color(hex: row.colorHex) ?? .purple).opacity(0.6), radius: 4)

                            VStack(alignment: .leading, spacing: 2) {
                                HStack {
                                    Text(row.name).font(.body.weight(.semibold))
                                    if row.isBot {
                                        Text("BOT")
                                            .font(.caption2.weight(.bold))
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(.orange.opacity(0.3), in: Capsule())
                                    }
                                    if !row.alive {
                                        Text(de ? "raus" : "out")
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Text(de
                                      ? "KOs: \(row.knockouts) · Kübel: \(row.paintDelta >= 0 ? "+" : "")\(row.paintDelta)"
                                      : "KOs: \(row.knockouts) · Buckets: \(row.paintDelta >= 0 ? "+" : "")\(row.paintDelta)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if row.place == 1 {
                                Image(systemName: "crown.fill").foregroundStyle(.yellow)
                            }
                        }
                        .listRowBackground(
                            row.id == "local" ? Color.cyan.opacity(0.12) : Color.clear
                        )
                    }
                }

                Section {
                    HStack {
                        Image(systemName: "paintbucket.fill").foregroundStyle(.orange)
                        Text(de ? "Deine Farbkübel gesamt" : "Your total buckets")
                        Spacer()
                        Text("\(localPaintTotal)")
                            .font(.title3.monospacedDigit().bold())
                    }
                }
            }
            .navigationTitle(de ? "Ergebnis" : "Results")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(de ? "Fertig" : "Done", action: onDone)
                }
            }
        }
    }
}

private extension Color {
    init?(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("#") { s.removeFirst() }
        guard s.count == 6, let v = UInt64(s, radix: 16) else { return nil }
        self.init(
            red: Double((v >> 16) & 0xFF) / 255,
            green: Double((v >> 8) & 0xFF) / 255,
            blue: Double(v & 0xFF) / 255
        )
    }
}
