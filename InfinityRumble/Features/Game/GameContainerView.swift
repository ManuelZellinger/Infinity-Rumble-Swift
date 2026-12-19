import SwiftUI
import SpriteKit

struct GameContainerView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var holder = GameSceneHolder()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var hSize

    var body: some View {
        ZStack {
            SpriteView(scene: holder.scene, options: [.allowsTransparency]).ignoresSafeArea()
            VStack {
                HStack {
                    Button { dismiss() } label: {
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
                Spacer()
                controls
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .irExclusiveDirectTouch()
        .irKeyboardControls(
            onMove: { dx, dy in holder.scene.setMove(dx: dx, dy: dy) },
            onFire: { primaryAction() }
        )
        .onAppear { holder.configure(from: appState) }
    }

    private var modeTitle: String {
        GameModeID(rawValue: appState.lastMode) ?.displayDE ?? appState.lastMode.uppercased()
    }
    private var rulesHint: String {
        let id = GameModeID(rawValue: appState.lastMode) ?? .box
        if id.rules.canFallOff { return "Map schrumpft · Fall möglich · Krone = Knockouts" }
        if id.rules.shrinksArena { return "Map schrumpft · kein Fall" }
        return "Map fest · Farbkampf"
    }

    @ViewBuilder
    private var controls: some View {
        HStack(alignment: .bottom) {
            VirtualJoystick(size: max(88, 90 * appState.joystickSize)) { dx, dy in
                // stick: x = turn, y = forward (direction-locked in scene)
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
        let id = GameModeID(rawValue: appState.lastMode) ?? .box
        return id.rules.usesBoxingGloves ? "hand.raised.fill" : "flame.fill"
    }
    private var primaryColor: Color {
        let id = GameModeID(rawValue: appState.lastMode) ?? .box
        return id.rules.usesBoxingGloves ? .cyan : .red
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
                    let len = sqrt(d.width * d.width + d.height * d.height)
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
