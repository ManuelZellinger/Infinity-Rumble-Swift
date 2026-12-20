import SwiftUI

enum GameMode: String, CaseIterable, Identifiable {
    case box, block, colorFight
    var id: String { rawValue }
    var modeID: GameModeID { GameModeID(rawValue: rawValue) ?? .box }
    func title(_ de: Bool) -> String {
        switch self {
        case .box: return de ? "Box / Schubsen" : "Box / Push"
        case .block: return de ? "Schießen" : "Shoot"
        case .colorFight: return de ? "Farbkampf" : "Color Fight"
        }
    }
    func subtitle(_ de: Bool) -> String {
        switch self {
        case .box:
            return de ? "Map schrumpft · runterfallen · Handschuhe · Krone für Knockouts" : "Shrinking map · fall off · gloves · crown"
        case .block:
            return de ? "Map schrumpft · 2 Waffen · Würfel-Deckung · kein Fallen" : "Shrink · dual guns · cube cover · no fall"
        case .colorFight:
            return de ? "Map fest · einfärben · 2 Min · Original-Teams zählen" : "Fixed map · paint · 2 min · original teams"
        }
    }
    var icon: String {
        switch self {
        case .box: return "hand.raised.fill"
        case .block: return "target"
        case .colorFight: return "paintpalette.fill"
        }
    }
}

enum LobbyKind: String, CaseIterable, Identifiable {
    case friendsOnly, friendsOnline, onlineOnly, privateLobby
    var id: String { rawValue }
    func title(_ de: Bool) -> String {
        switch self {
        case .friendsOnly: return de ? "Nur Freunde" : "Friends only"
        case .friendsOnline: return de ? "Freunde + Online" : "Friends + Online"
        case .onlineOnly: return de ? "Online / Bots" : "Online / Bots"
        case .privateLobby: return de ? "Private Lobby" : "Private lobby"
        }
    }
}

struct PlaySetupView: View {
    @EnvironmentObject private var appState: AppState
    @Binding var path: NavigationPath
    @State private var mode: GameMode = .box
    @State private var lobby: LobbyKind = .onlineOnly
    @State private var teamCount = 2
    @State private var perTeam = 3

    private var de: Bool { appState.language == "de" }
    private var totalPlayers: Int { teamCount * perTeam }

    var body: some View {
        ZStack {
            NeonBackground(animated: !appState.reduceMotion && appState.particles)
            ScrollView {
                VStack(spacing: 14) {
                    header
                    modePicker
                    modeInfo
                    lobbyPicker
                    if mode == .colorFight {
                        teamSliders(maxTeams: 10, labelTeams: de ? "Teams" : "Teams")
                    } else {
                        teamSliders(maxTeams: 10, labelTeams: de ? "Teams" : "Teams")
                    }
                    matchmakingHint
                    startButton
                }
                .padding(16)
                .irAdaptiveWidth()
            }
        }
        .navigationTitle(de ? "Spiel starten" : "Start match")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            mode = GameMode(rawValue: appState.lastMode) ?? .box
            lobby = LobbyKind(rawValue: appState.lastLobby) ?? .onlineOnly
            teamCount = appState.teamCount
            perTeam = appState.perTeam
        }
    }

    private var header: some View {
        HStack {
            Image(systemName: "paintbucket.fill").foregroundStyle(.orange)
            Text("\(appState.paintBuckets)")
                .font(.headline.monospacedDigit())
            Text(de ? "Farbkübel · Matchmaking bevorzugt ähnliche Werte" : "Buckets · similar MMR preferred")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(12)
        .irGlass(16)
    }

    private var modePicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(de ? "Modus" : "Mode").font(.headline)
            ForEach(GameMode.allCases) { m in
                Button {
                    mode = m
                    Haptics.light()
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: m.icon)
                            .foregroundStyle(mode == m ? .cyan : .secondary)
                            .frame(width: 28)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(m.title(de)).font(.body.weight(.semibold))
                            Text(m.subtitle(de)).font(.caption2).foregroundStyle(.secondary).lineLimit(2)
                        }
                        Spacer()
                        if mode == m {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(.cyan)
                        }
                    }
                    .padding(12)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .irGlass(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(mode == m ? Color.cyan.opacity(0.6) : .clear, lineWidth: 1.5)
                )
            }
        }
    }

    private var modeInfo: some View {
        Group {
            if mode == .box {
                tip(de ? "Krone = meiste Knockouts (+6 Kübel). Letzter auf der Map +5." : "Crown = most KOs (+6). Last alive +5.")
            } else if mode == .block {
                tip(de ? "Zwei Waffen · Deckung aus Würfeln · Map wird kleiner." : "Dual weapons · cube cover · map shrinks.")
            } else {
                tip(de ? "Nur Start-Team zählt am Ende. Map bleibt groß." : "Only starting team counts. Map stays large.")
            }
        }
    }

    private func tip(_ text: String) -> some View {
        Text(text)
            .font(.caption)
            .foregroundStyle(.secondary)
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .irGlass(12)
    }

    private var lobbyPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Lobby").font(.headline)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(LobbyKind.allCases) { k in
                    Button {
                        lobby = k
                        Haptics.light()
                    } label: {
                        Text(k.title(de))
                            .font(.caption.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .irGlass(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(lobby == k ? Color.purple.opacity(0.7) : .clear, lineWidth: 1.5)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            if lobby == .onlineOnly || lobby == .friendsOnline {
                Text(de ? "Keine Spieler online → Bots mit Fake-Namen füllen auf." : "No players online → bots fill slots.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func teamSliders(maxTeams: Int, labelTeams: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(de ? "Aufstellung" : "Lineup").font(.headline)
            HStack {
                Text("\(labelTeams): \(teamCount)")
                Spacer()
                Text(de ? "pro Team: \(perTeam)" : "per team: \(perTeam)")
            }
            .font(.subheadline.monospacedDigit())
            Stepper(de ? "Teams: \(teamCount)" : "Teams: \(teamCount)", value: $teamCount, in: 2...maxTeams)
            Stepper(de ? "Spieler pro Team: \(perTeam)" : "Players / team: \(perTeam)", value: $perTeam, in: 1...10)
            Text(de ? "Gesamt: \(totalPlayers) (Rest = Bots)" : "Total: \(totalPlayers) (rest = bots)")
                .font(.caption)
                .foregroundStyle(.cyan)
        }
        .padding(12)
        .irGlass(16)
    }

    private var matchmakingHint: some View {
        HStack(spacing: 8) {
            Image(systemName: "person.3.sequence.fill").foregroundStyle(.mint)
            Text(de
                 ? "Es werden Gegner mit ähnlichen Farbkübeln gesucht (\(max(0, appState.paintBuckets - 8))…\(appState.paintBuckets + 8))."
                 : "Seeking similar bucket counts (\(max(0, appState.paintBuckets - 8))…\(appState.paintBuckets + 8)).")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(10)
        .irGlass(12)
    }

    private var startButton: some View {
        Button {
            appState.lastMode = mode.rawValue
            appState.lastLobby = lobby.rawValue
            appState.teamCount = teamCount
            appState.perTeam = perTeam
            appState.persistSettings()
            Haptics.light()
            path.append(AppScreen.game)
        } label: {
            HStack {
                Image(systemName: "play.fill")
                Text(de ? "Start" : "Start").font(.title3.weight(.bold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .foregroundStyle(.white)
            .background(LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing), in: RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
        .irTouchTarget(52)
        .padding(.top, 4)
    }
}
