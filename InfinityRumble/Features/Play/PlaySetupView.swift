import SwiftUI

enum GameMode: String, CaseIterable, Identifiable {
    case box, block, colorFight
    var id: String { rawValue }
    func title(_ de: Bool) -> String {
        switch self {
        case .box: return de ? "Boxkampf" : "Box Arena"
        case .block: return de ? "Block-Arena" : "Block Arena"
        case .colorFight: return de ? "Farbkampf" : "Color Fight"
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
        case .onlineOnly: return de ? "Nur Online" : "Online only"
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

    var body: some View {
        ZStack {
            Color.black.opacity(0.93).ignoresSafeArea()
            ScrollView {
                VStack(spacing: 14) {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(appState.t("Modus", "Mode")).font(.headline)
                            Picker("", selection: $mode) {
                                ForEach(GameMode.allCases) { m in
                                    Text(m.title(appState.language == "de")).tag(m)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                    }
                    GlassCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Lobby").font(.headline)
                            ForEach(LobbyKind.allCases) { k in
                                Button { lobby = k } label: {
                                    HStack {
                                        Text(k.title(appState.language == "de"))
                                        Spacer()
                                        if lobby == k {
                                            Image(systemName: "checkmark.circle.fill").foregroundStyle(.cyan)
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    GlassCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Teams").font(.headline)
                            Stepper("\(appState.t("Teams", "Teams")): \(teamCount)", value: $teamCount, in: 2...10)
                            Stepper("\(appState.t("Pro Team", "Per team")): \(perTeam)", value: $perTeam, in: 1...10)
                            if mode == .colorFight {
                                Text(appState.t(
                                    "2 Min · Treffer färbt um · Ranking nach Original-Team",
                                    "2 min · hit infects · ranking by original team"
                                ))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            }
                        }
                    }
                    Button {
                        appState.lastMode = mode.rawValue
                        appState.lastTeamCount = teamCount
                        appState.lastPerTeam = perTeam
                        appState.save()
                        path.append(AppScreen.game)
                    } label: {
                        Text(appState.t("Spiel starten", "Start game"))
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.cyan)
                }
                .padding(18)
            }
        }
        .navigationTitle(appState.t("Spielen", "Play"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            mode = GameMode(rawValue: appState.lastMode) ?? .box
            teamCount = appState.lastTeamCount
            perTeam = appState.lastPerTeam
        }
    }
}
