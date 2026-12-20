import SwiftUI

enum GameMode: String, CaseIterable, Identifiable {
    case box, block, colorFight
    var id: String { rawValue }
    func title(_ de: Bool) -> String {
        switch self {
        case .box: return de ? "Box / Schubsen" : "Box / Push"
        case .block: return de ? "Schießen" : "Shoot"
        case .colorFight: return de ? "Farbkampf" : "Color Fight"
        }
    }
    func subtitle(_ de: Bool) -> String {
        switch self {
        case .box: return de ? "Map schrumpft · fallen · Handschuhe · Krone" : "Shrink · fall · gloves · crown"
        case .block: return de ? "2 Waffen · Würfel-Deckung · schrumpft" : "Dual guns · cube cover"
        case .colorFight: return de ? "Map fest · einfärben · Original-Teams" : "Fixed map · paint"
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
        case .onlineOnly: return de ? "Online / Cross-Play" : "Online / Cross-Play"
        case .privateLobby: return de ? "Private Lobby" : "Private lobby"
        }
    }
}

struct PlaySetupView: View {
    @EnvironmentObject private var appState: AppState
    @Binding var path: NavigationPath
    @StateObject private var socket = RumbleSocket()
    @State private var mode: GameMode = .box
    @State private var lobby: LobbyKind = .onlineOnly
    @State private var teamCount = 2
    @State private var perTeam = 3
    @State private var crossStatus = ""

    private var de: Bool { appState.language == "de" }
    private var totalPlayers: Int { teamCount * perTeam }

    var body: some View {
        ZStack {
            NeonBackground(animated: !appState.reduceMotion && appState.particles)
            ScrollView {
                VStack(spacing: 14) {
                    header
                    crossPlayCard
                    modePicker
                    lobbyPicker
                    teamSliders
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
        .onDisappear { socket.disconnect() }
    }

    private var header: some View {
        HStack {
            Image(systemName: "paintbucket.fill").foregroundStyle(.orange)
            Text("\(appState.paintBuckets)").font(.headline.monospacedDigit())
            Text(de ? "Farbkübel" : "Buckets").font(.caption).foregroundStyle(.secondary)
            Spacer()
        }
        .padding(12)
        .irGlass(16)
    }

    private var crossPlayCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(de ? "Cross-Play iOS + Android" : "Cross-Play iOS + Android", systemImage: "antenna.radiowaves.left.and.right")
                .font(.headline)
            Text(de
                 ? "Gleiches Match · gleiches Protokoll. Server in Einstellungen. Offline = Bots."
                 : "Same match · same protocol. Server in Settings. Offline = bots.")
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack {
                Circle()
                    .fill(socket.connected ? Color.green : Color.orange)
                    .frame(width: 8, height: 8)
                Text(socket.connected
                      ? (de ? "Verbunden" : "Connected")
                      : (de ? "Lokal / Bots" : "Local / bots"))
                    .font(.caption.weight(.semibold))
                Spacer()
                Button(de ? "Verbinden" : "Connect") {
                    socket.connect(urlString: appState.serverURL)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        socket.sendHello(
                            playerId: appState.playerID,
                            name: appState.profile?.displayName ?? "Player",
                            buckets: appState.paintBuckets
                        )
                    }
                    crossStatus = de ? "Handshake…" : "Handshake…"
                }
                .buttonStyle(.bordered)
            }
            if let err = socket.lastError {
                Text(err).font(.caption2).foregroundStyle(.red)
            }
            if !crossStatus.isEmpty {
                Text(crossStatus).font(.caption2).foregroundStyle(.secondary)
            }
        }
        .padding(12)
        .irGlass(16)
    }

    private var modePicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(de ? "Modus" : "Mode").font(.headline)
            ForEach(GameMode.allCases) { m in
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { mode = m }
                    Haptics.light()
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: m.icon)
                            .foregroundStyle(mode == m ? .cyan : .secondary)
                            .frame(width: 28)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(m.title(de)).font(.body.weight(.semibold))
                            Text(m.subtitle(de)).font(.caption2).foregroundStyle(.secondary)
                        }
                        Spacer()
                        if mode == m {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(.cyan)
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .padding(12)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .irGlass(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(mode == m ? Color.cyan.opacity(0.65) : .clear, lineWidth: 1.5)
                )
                .scaleEffect(mode == m ? 1.02 : 1)
                .animation(.spring(response: 0.35, dampingFraction: 0.75), value: mode)
            }
        }
    }

    private var lobbyPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Lobby").font(.headline)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(LobbyKind.allCases) { k in
                    Button {
                        withAnimation(.easeOut(duration: 0.2)) { lobby = k }
                        Haptics.light()
                    } label: {
                        Text(k.title(de))
                            .font(.caption.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .irGlass(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(lobby == k ? Color.purple.opacity(0.75) : .clear, lineWidth: 1.5)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var teamSliders: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(de ? "Aufstellung" : "Lineup").font(.headline)
            Stepper(de ? "Teams: \(teamCount)" : "Teams: \(teamCount)", value: $teamCount, in: 2...10)
            Stepper(de ? "pro Team: \(perTeam)" : "per team: \(perTeam)", value: $perTeam, in: 1...10)
            Text(de ? "Gesamt \(totalPlayers) · offline Rest = Bots · online = iOS/Android" : "Total \(totalPlayers)")
                .font(.caption)
                .foregroundStyle(.cyan)
        }
        .padding(12)
        .irGlass(16)
    }

    private var startButton: some View {
        Button {
            appState.lastMode = mode.rawValue
            appState.lastLobby = lobby.rawValue
            appState.teamCount = teamCount
            appState.perTeam = perTeam
            appState.persistSettings()
            if socket.connected {
                socket.sendJoin(mode: mode.rawValue, lobby: lobby.rawValue, teamCount: teamCount, perTeam: perTeam)
            }
            Haptics.medium()
            path.append(AppScreen.game)
        } label: {
            HStack {
                Image(systemName: "play.fill")
                Text("Start").font(.title3.weight(.bold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .foregroundStyle(.white)
            .background(
                LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing),
                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
            )
            .shadow(color: .cyan.opacity(0.35), radius: 12, y: 4)
        }
        .buttonStyle(.plain)
        .irTouchTarget(52)
        .padding(.top, 4)
    }
}
