import SwiftUI
import SpriteKit

struct GameContainerView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var holder = GameSceneHolder()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var hSize
    @State private var showResult = false
    @State private var lastDelta = 0
    @State private var botLine = ""

    var body: some View {
        ZStack {
            SpriteView(scene: holder.scene, options: [.allowsTransparency]).ignoresSafeArea()
            VStack {
                topBar
                Spacer()
                if !botLine.isEmpty {
                    Text(botLine)
                        .font(.caption2)
                        .padding(8)
                        .irGlass(10)
                }
                controls
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .irExclusiveDirectTouch()
        .irKeyboardControls(
            onMove: { dx, dy in holder.scene.setMove(dx: dx, dy: dy) },
            onFire: { primaryAction() }
        )
        .onAppear {
            holder.configure(from: appState)
            let slots = max(2, appState.teamCount * appState.perTeam)
            let session = MatchSession.startWithBots(
                mode: GameModeID(rawValue: appState.lastMode) ?? .box,
                totalSlots: slots,
                humanName: appState.profile?.displayName ?? "You"
            )
            botLine = session.botNames.isEmpty
                ? ""
                : (appState.language == "de"
                   ? "Bots: \(session.botNames.joined(separator: ", "))"
                   : "Bots: \(session.botNames.joined(separator: ", "))")
            holder.pendingSession = session
        }
        .sheet(isPresented: $showResult) {
            resultSheet
        }
    }

    private var topBar: some View {
        HStack {
            Button {
                finishDemoMatch()
            } label: {
                Image(systemName: "xmark").frame(width: 44, height: 44)
            }
            .irGlass(18)
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(modeTitle).font(.caption.weight(.bold))
                Text(rulesHint).font(.caption2).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12).padding(.vertical, 8)
            .irGlass(16)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var resultSheet: some View {
        VStack(spacing: 16) {
            Text(appState.language == "de" ? "Match vorbei" : "Match over")
                .font(.title2.bold())
            HStack {
                Image(systemName: "paintbucket.fill").foregroundStyle(.orange)
                Text(lastDelta >= 0 ? "+\(lastDelta)" : "\(lastDelta)")
                    .font(.largeTitle.monospacedDigit().bold())
                    .foregroundStyle(lastDelta >= 0 ? .green : .red)
            }
            Text(appState.language == "de"
                  ? "Farbkübel gesamt: \(appState.paintBuckets)"
                  : "Total buckets: \(appState.paintBuckets)")
                .foregroundStyle(.secondary)
            Button(appState.language == "de" ? "Weiter" : "Done") {
                showResult = false
                dismiss()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(24)
        .presentationDetents([.medium])
    }

    /// Demo: end match with plausible placement so rewards feel real
    private func finishDemoMatch() {
        var session = holder.pendingSession ?? MatchSession(
            mode: GameModeID(rawValue: appState.lastMode) ?? .box,
            localPlace: 2, teamRank: 2, originalTeamRank: 2, knockoutKing: false, botNames: []
        )
        let id = session.mode
        switch id {
        case .box:
            session.localPlace = 1
            session.knockoutKing = true
        case .block:
            session.localPlace = 2
            session.teamRank = appState.teamCount > 1 ? 1 : nil
        case .colorFight:
            session.originalTeamRank = 1
        }
        let delta = session.paintDelta()
        lastDelta = delta
        appState.applyPaintReward(delta)
        showResult = true
    }

    private var modeTitle: String {
        GameModeID(rawValue: appState.lastMode)?.displayDE ?? appState.lastMode
    }
    private var rulesHint: String {
        switch GameModeID(rawValue: appState.lastMode) ?? .box {
        case .box: return appState.language == "de" ? "Schubsen · Fallen · Krone" : "Push · fall · crown"
        case .block: return appState.language == "de" ? "2 Waffen · Deckung" : "Dual guns · cover"
        case .colorFight: return appState.language == "de" ? "Einfärben · fest" : "Paint · fixed"
        }
    }

    private var controls: some View {
        HStack(alignment: .bottom) {
            VirtualJoystick(size: max(88, 90 * appState.joystickSize)) { dx, dy in
                holder.scene.setMove(dx: dx, dy: dy)
            }
            Spacer()
            Button { primaryAction() } label: {
                Circle()
                    .fill(primaryColor.opacity(0.95))
                    .frame(width: 72, height: 72)
                    .overlay(Image(systemName: primaryIcon).font(.title2).foregroundStyle(.white))
            }
            .irGlass(36)
            .irTouchTarget(72)
        }
        .padding(.horizontal, hSize == .compact ? 20 : 40)
        .padding(.bottom, 28)
    }

    private var primaryIcon: String {
        (GameModeID(rawValue: appState.lastMode) ?? .box).rules.usesBoxingGloves ? "hand.raised.fill" : "target"
    }
    private var primaryColor: Color {
        (GameModeID(rawValue: appState.lastMode) ?? .box).rules.usesBoxingGloves ? .cyan : .red
    }
    private func primaryAction() {
        let id = GameModeID(rawValue: appState.lastMode) ?? .box
        if id.rules.usesBoxingGloves { holder.scene.shove() }
        else { holder.scene.fire() }
        Haptics.light()
    }
}

struct VirtualJoystick: View {
    var size: CGFloat
    var onMove: (CGFloat, CGFloat) -> Void
    @State private var drag: CGSize = .zero
    var body: some View {
        ZStack {
            Circle().strokeBorder(.white.opacity(0.35), lineWidth: 2).background(Circle().fill(.ultraThinMaterial))
            Circle().fill(.white.opacity(0.85)).frame(width: size * 0.4, height: size * 0.4).offset(drag)
        }
        .frame(width: size, height: size)
        .contentShape(Circle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { v in
                    let maxR = size * 0.32
                    var d = v.translation
                    let len = hypot(d.width, d.height)
                    if len > maxR { d.width *= maxR / len; d.height *= maxR / len }
                    drag = d
                    onMove(d.width / maxR, -d.height / maxR)
                }
                .onEnded { _ in drag = .zero; onMove(0, 0) }
        )
    }
}

@MainActor
final class GameSceneHolder: ObservableObject {
    let scene: ArenaScene
    var pendingSession: MatchSession?
    init() {
        scene = ArenaScene(size: CGSize(width: 900, height: 1400))
        scene.scaleMode = .resizeFill
    }
    func configure(from state: AppState) {
        scene.autoFocus = state.autoFocus
        scene.autoShoot = state.autoShoot
        scene.tracersEnabled = state.tracers
        scene.cameraNear = state.cameraMode == 0
        scene.faceId = state.profile?.faceId ?? 0
        scene.patternId = state.profile?.patternId ?? 0
        scene.mode = GameModeID(rawValue: state.lastMode) ?? .box
    }
}
