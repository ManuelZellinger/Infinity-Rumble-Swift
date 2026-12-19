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
    @State private var teamCount: Int = 2
    @State private var perTeam: Int = 3

    var body: some View {
        ZStack {
            Color.black.opacity(0.92).ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(appState.language == "de" ? "Modus" : "Mode").font(.headline)
                            Picker("", selection: $mode) {
                                ForEach(GameMode.allCases) { m in
                                    Text(m.title(appState.language == "de")).tag(m)
                                }
                            }
                            .pickerStyle(.segmented)
                        }
                    }

                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(appState.language == "de" ? "Lobby" : "Lobby").font(.headline)
                            ForEach(LobbyKind.allCases) { k in
                                Button {
                                    lobby = k
                                } label: {
                                    HStack {
                                        Text(k.title(appState.language == "de"))
                                        Spacer()
                                        if lobby == k {
                                            Image(systemName: "checkmark.circle.fill").foregroundStyle(.cyan)
                                        }
                                    }
                                    .padding(.vertical, 6)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(appState.language == "de" ? "Teams" : "Teams").font(.headline)
                            Stepper(appState.language == "de" ? "Teams: \(teamCount)" : "Teams: \(teamCount)",
                                    value: $teamCount, in: 2...10)
                            Stepper(appState.language == "de" ? "Spieler pro Team: \(perTeam)" : "Players per team: \(perTeam)",
                                    value: $perTeam, in: 1...10)
                            if mode == .colorFight {
                                Text(appState.language == "de"
                                      ? "Farbkampf: 2 Minuten, Ansteckung per Treffer, Ranking nach Original-Team"
                                      : "Color Fight: 2 min, infection on hit, ranking by original team")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    Button {
                        path.append(AppScreen.game)
                    } label: {
                        Text(appState.language == "de" ? "Spiel starten" : "Start game")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.cyan)
                }
                .padding(20)
            }
        }
        .navigationTitle(appState.language == "de" ? "Spielen" : "Play")
        .navigationBarTitleDisplayMode(.inline)
    }
}
