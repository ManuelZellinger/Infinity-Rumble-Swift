import SwiftUI
import SpriteKit

struct GameContainerView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var sceneHolder = GameSceneHolder()

    var body: some View {
        ZStack {
            SpriteView(scene: sceneHolder.scene)
                .ignoresSafeArea()
            VStack {
                HStack {
                    Button {
                        // leave
                    } label: {
                        Image(systemName: "xmark")
                            .padding(12)
                    }
                    .irGlassCapsule()
                    Spacer()
                    Text("Infinity Rumble")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .irGlassCapsule()
                }
                .padding()
                Spacer()
                // Virtual joystick placeholder — size from settings
                HStack {
                    Circle()
                        .strokeBorder(.white.opacity(0.35), lineWidth: 2)
                        .background(Circle().fill(.ultraThinMaterial))
                        .frame(
                            width: 90 * appState.joystickSize,
                            height: 90 * appState.joystickSize
                        )
                    Spacer()
                    Circle()
                        .fill(.red.opacity(0.85))
                        .frame(width: 64, height: 64)
                        .overlay(Image(systemName: "flame.fill").foregroundStyle(.white))
                        .irGlassCapsule()
                }
                .padding(28)
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            sceneHolder.configure(from: appState)
        }
    }
}

@MainActor
final class GameSceneHolder: ObservableObject {
    let scene: ArenaScene

    init() {
        scene = ArenaScene(size: CGSize(width: 800, height: 1200))
        scene.scaleMode = .resizeFill
    }

    func configure(from state: AppState) {
        scene.autoFocus = state.autoFocus
        scene.autoShoot = state.autoShoot
        scene.tracersEnabled = state.tracers
        scene.cameraNear = state.cameraMode == 0
    }
}

final class ArenaScene: SKScene {
    var autoFocus = true
    var autoShoot = false
    var tracersEnabled = true
    var cameraNear = true

    private var player: SKShapeNode?
    private var angle: CGFloat = 0

    override func didMove(to view: SKView) {
        backgroundColor = .black
        let arena = SKShapeNode(rectOf: CGSize(width: size.width * 0.85, height: size.height * 0.55), cornerRadius: 24)
        arena.strokeColor = SKColor.cyan.withAlphaComponent(0.6)
        arena.lineWidth = 3
        arena.position = CGPoint(x: size.width / 2, y: size.height / 2)
        arena.name = "arena"
        addChild(arena)

        let ball = SKShapeNode(circleOfRadius: 22)
        ball.fillColor = SKColor.cyan
        ball.strokeColor = .white
        ball.glowWidth = 8
        ball.position = arena.position
        ball.name = "player"
        addChild(ball)
        player = ball
    }

    override func update(_ currentTime: TimeInterval) {
        // Physics / multiplayer hooks go here; server remains authoritative.
    }
}
