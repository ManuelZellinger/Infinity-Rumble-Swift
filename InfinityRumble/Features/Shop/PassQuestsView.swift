import SwiftUI

struct PassQuestsView: View {
    @EnvironmentObject private var appState: AppState
    @State private var active: [QuestDef] = []
    @State private var tokenChoices: [TokenTrackReward] = []
    @State private var showTokenPick = false
    private var de: Bool { appState.language == "de" }
    private var season: SeasonInfo { .current }

    var body: some View {
        ZStack {
            NeonBackground(animated: !appState.reduceMotion && appState.particles)
            ScrollView {
                VStack(spacing: 14) {
                    seasonHeader
                    passCard
                    tokenTrack
                    questStackSection
                }
                .padding(16)
            }
        }
        .navigationTitle(de ? "Pass & Quests" : "Pass & Quests")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { reloadQuests() }
        .sheet(isPresented: $showTokenPick) {
            tokenPickSheet
        }
    }

    private var seasonHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(season.title(de)).font(.headline)
                Text(de ? "Saison #\(season.number)" : "Season #\(season.number)")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Label("\(appState.seasonTokens)", systemImage: "hexagon.fill")
                    .foregroundStyle(.cyan)
                Text("Tokens").font(.caption2).foregroundStyle(.secondary)
            }
            .font(.subheadline.weight(.bold).monospacedDigit())
        }
        .padding(14)
        .irGlass(16)
    }

    private var passCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Infinity Rumble Pass").font(.headline)
                Spacer()
                if appState.passActive {
                    Text(de ? "AKTIV" : "ACTIVE")
                        .font(.caption.weight(.black))
                        .padding(.horizontal, 8).padding(.vertical, 4)
                        .background(Color.green.opacity(0.3), in: Capsule())
                }
            }
            Text(de
                  ? "\(IRPass.priceLabel) · 2× Münzen · 2× Tokens · Quests überspringen"
                  : "\(IRPass.priceLabel) · 2× coins · 2× tokens · skip quests")
                .font(.caption)
                .foregroundStyle(.secondary)
            if !appState.passActive {
                Button {
                    // TODO: StoreKit 2 purchase IRPass.productId
                    appState.activatePassSimulated()
                    Haptics.medium()
                } label: {
                    Text(de ? "Pass freischalten · \(IRPass.priceLabel)" : "Unlock Pass · \(IRPass.priceLabel)")
                        .font(.subheadline.weight(.bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing), in: RoundedRectangle(cornerRadius: 14))
                        .foregroundStyle(.black)
                }
                .buttonStyle(ScalePressStyle())
            }
        }
        .padding(14)
        .irGlass(18)
    }

    private var tokenTrack: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(de ? "Token-Freischaltung" : "Token unlocks")
                .font(.headline)
            Text(de
                  ? "Nächstes Unlock: \(appState.nextTokenCost()) Tokens · immer 3 neue Sachen zur Wahl"
                  : "Next unlock: \(appState.nextTokenCost()) tokens · always 3 new choices")
                .font(.caption)
                .foregroundStyle(.secondary)
            ProgressView(value: Double(min(appState.seasonTokens, appState.nextTokenCost())), total: Double(appState.nextTokenCost()))
            Button {
                tokenChoices = TokenTrack.choices(
                    owned: appState.allOwnedItemIds(),
                    unlockedCount: appState.tokenUnlocks,
                    de: de
                )
                showTokenPick = true
            } label: {
                Text(de ? "3 Optionen wählen" : "Pick from 3")
                    .font(.subheadline.weight(.bold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(appState.canAffordTokenUnlock() ? Color.cyan.opacity(0.35) : Color.gray.opacity(0.25), in: RoundedRectangle(cornerRadius: 14))
            }
            .disabled(!appState.canAffordTokenUnlock())
            .buttonStyle(ScalePressStyle())
        }
        .padding(14)
        .irGlass(18)
    }

    private var questStackSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(de ? "Quest-Stapel (10 aktiv)" : "Quest stack (10 active)")
                .font(.headline)
            Text(de ? "Unendlich · erledigte werden nachgelegt" : "Infinite · completed are replaced")
                .font(.caption2).foregroundStyle(.secondary)

            ForEach(active) { q in
                questRow(q)
            }
        }
        .padding(14)
        .irGlass(18)
    }

    private func questRow(_ q: QuestDef) -> some View {
        let prog = appState.questProgress[q.progressKey, default: 0]
        let done = appState.claimedQuestIds.contains(q.id)
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(q.title(de)).font(.subheadline.weight(.semibold))
                Spacer()
                if appState.passActive {
                    Button {
                        if appState.skipQuestWithPass(q) {
                            active = QuestStack.replaceCompleted(active: active, completedId: q.id, seed: Int(Date().timeIntervalSince1970))
                            Haptics.light()
                        }
                    } label: {
                        Text(de ? "Skip" : "Skip").font(.caption2.weight(.bold))
                    }
                    .buttonStyle(.bordered)
                }
            }
            ProgressView(value: Double(min(prog, q.target)), total: Double(q.target))
            HStack {
                Text("\(min(prog, q.target))/\(q.target)")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    if appState.claimQuestStacked(q) {
                        active = QuestStack.replaceCompleted(active: active, completedId: q.id, seed: Int(Date().timeIntervalSince1970))
                        Haptics.medium()
                    }
                } label: {
                    Text(done ? "✓" : "+\(appState.questCoinReward(q.coinReward))💰 +Tok")
                        .font(.caption.weight(.bold))
                }
                .disabled(done || prog < q.target)
            }
        }
        .padding(10)
        .background(Color.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 12))
    }

    private var tokenPickSheet: some View {
        NavigationStack {
            List {
                Section(de ? "Wähle 1 von 3 (noch nicht besitzt)" : "Pick 1 of 3 (not owned)") {
                    ForEach(tokenChoices) { c in
                        Button {
                            if appState.pickTokenUnlock(c) {
                                showTokenPick = false
                                Haptics.medium()
                            }
                        } label: {
                            HStack {
                                RoundedRectangle(cornerRadius: 8).fill(c.rarity.background).frame(width: 36, height: 36)
                                VStack(alignment: .leading) {
                                    Text(c.label(de)).font(.subheadline.weight(.semibold))
                                    Text(c.rarity.title(de)).font(.caption2).foregroundStyle(c.rarity.badgeColor)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(de ? "Freischalten" : "Unlock")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(de ? "Abbrechen" : "Cancel") { showTokenPick = false }
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func reloadQuests() {
        let seed = Int(Date().timeIntervalSince1970) / 3600
        active = QuestStack.ensureActive(seed: seed, existing: active)
    }
}
