import SwiftUI

struct QuestsView: View {
    @EnvironmentObject private var appState: AppState
    @State private var quests: [QuestDef] = []
    private var de: Bool { appState.language == "de" }

    var body: some View {
        ZStack {
            NeonBackground(animated: false)
            List {
                Section(de ? "Unendliche Quest-Pool" : "Infinite quest pool") {
                    ForEach(quests) { q in
                        let prog = appState.questProgress[q.progressKey, default: 0]
                        let done = appState.claimedQuestIds.contains(q.id)
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(q.title(de)).font(.subheadline.weight(.semibold))
                                ProgressView(value: Double(min(prog, q.target)), total: Double(q.target))
                                Text("\(min(prog, q.target))/\(q.target)")
                                    .font(.caption2.monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button {
                                if appState.claimQuest(q) { Haptics.medium() }
                            } label: {
                                Text(done ? "✓" : "+\(q.coinReward)")
                                    .font(.caption.weight(.bold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(done ? Color.green.opacity(0.3) : Color.yellow.opacity(0.25), in: Capsule())
                            }
                            .disabled(done || prog < q.target)
                        }
                    }
                }
                Section {
                    Button(de ? "Neue Quests generieren" : "Generate new quests") {
                        let seed = Int(Date().timeIntervalSince1970) / 3600
                        quests = QuestFactory.dailyPool(seed: seed, count: 8)
                    }
                }
            }
            .scrollContentBackground(.hidden)
        }
        .navigationTitle(de ? "Quests" : "Quests")
        .onAppear {
            if quests.isEmpty {
                let seed = Int(Date().timeIntervalSince1970) / 3600
                quests = QuestFactory.dailyPool(seed: seed, count: 8)
            }
        }
    }
}
