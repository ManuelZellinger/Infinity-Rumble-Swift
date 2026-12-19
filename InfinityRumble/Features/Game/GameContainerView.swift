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
                        Image(systemName: "xmark")
                            .frame(width: 44, height: 44)
                    }
                    .irGlass(18)
                    .irTouchTarget(44)
                    Spacer()
                    Text(appState.lastMode.uppercased())
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 12).padding(.vertical, 10)
                        .irGlass(16)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                Spacer()
                HStack(alignment: .bottom) {
                    VirtualJoystick(size: max(88, 90 * appState.joystickSize)) { dx, dy in
                        holder.scene.setMove(dx: dx, dy: dy)
                    }
                    Spacer()
                    Button {
                        holder.scene.fire()
                        Haptics.light()
                    } label: {
                        Circle()
                            .fill(.red.opacity(0.9))
                            .frame(width: 72, height: 72)
                            .overlay(Image(systemName: "flame.fill").font(.title2).foregroundStyle(.white))
                    }
                    .irGlass(36)
                    .irTouchTarget(72)
                }
                .padding(.horizontal, hSize == .compact ? 20 : 40)
                .padding(.bottom, 28)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .irExclusiveDirectTouch()
        .irKeyboardControls(
            onMove: { dx, dy in holder.scene.setMove(dx: dx, dy: dy) },
            onFire: { holder.scene.fire(); Haptics.light() }
        )
        .irHandoff(type: IRUserActivity.playType, title: "Playing Infinity Rumble")
        .onAppear { holder.configure(from: appState) }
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
                    if len > maxR {
                        d.width = d.width / len * maxR
                        d.height = d.height / len * maxR
                    }
                    drag = d
                    onMove(d.width / maxR, -d.height / maxR)
                }
                .onEnded { _ in
                    drag = .zero
                    onMove(0, 0)
                }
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
    }
}

final class ArenaScene: SKScene {
    var autoFocus = true
    var autoShoot = false
    var tracersEnabled = true
    var cameraNear = true
    var faceId = 0
    var patternId = 0
    private var player: SKShapeNode?
    private var velocity = CGVector.zero
    private var angle: CGFloat = 0
    private var arenaNode: SKShapeNode?
    private var arenaScale: CGFloat = 1
    private var lastFire: TimeInterval = 0

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.02, green: 0.02, blue: 0.05, alpha: 1)
        physicsWorld.gravity = .zero
        let arena = SKShapeNode(rectOf: CGSize(width: size.width * 0.82, height: size.height * 0.5), cornerRadius: 28)
        arena.strokeColor = SKColor.cyan.withAlphaComponent(0.7)
        arena.lineWidth = 3
        arena.fillColor = SKColor.cyan.withAlphaComponent(0.04)
        arena.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(arena)
        arenaNode = arena
        let ball = SKShapeNode(circleOfRadius: 24)
        ball.fillColor = .cyan
        ball.strokeColor = .white
        ball.glowWidth = 10
        ball.position = arena.position
        ball.physicsBody = SKPhysicsBody(circleOfRadius: 24)
        ball.physicsBody?.linearDamping = 1.2
        addChild(ball)
        player = ball
        let cam = SKCameraNode()
        camera = cam
        addChild(cam)
        cam.position = ball.position
    }

    func setMove(dx: CGFloat, dy: CGFloat) {
        velocity = CGVector(dx: dx * 280, dy: dy * 280)
        if abs(dx) + abs(dy) > 0.05 { angle = atan2(dy, dx) }
    }

    func fire() {
        guard let player else { return }
        let now = CACurrentMediaTime()
        guard now - lastFire > 0.22 else { return }
        lastFire = now
        let bullet = SKShapeNode(circleOfRadius: 5)
        bullet.fillColor = .red
        bullet.glowWidth = 6
        bullet.position = player.position
        addChild(bullet)
        let dx = cos(angle) * 520, dy = sin(angle) * 520
        bullet.run(.sequence([.move(by: CGVector(dx: dx, dy: dy), duration: 0.45), .fadeOut(withDuration: 0.1), .removeFromParent()]))
        if tracersEnabled {
            let path = CGMutablePath()
            path.move(to: player.position)
            let mid = CGPoint(x: player.position.x + cos(angle) * 80 + sin(angle) * 18, y: player.position.y + sin(angle) * 80 - cos(angle) * 18)
            let end = CGPoint(x: player.position.x + cos(angle) * 200, y: player.position.y + sin(angle) * 200)
            path.addQuadCurve(to: end, control: mid)
            let tracer = SKShapeNode(path: path)
            tracer.strokeColor = SKColor.red.withAlphaComponent(0.85)
            tracer.lineWidth = 3
            tracer.glowWidth = 8
            addChild(tracer)
            tracer.run(.sequence([.fadeOut(withDuration: 0.35), .removeFromParent()]))
        }
        player.physicsBody?.applyImpulse(CGVector(dx: -cos(angle) * 8, dy: -sin(angle) * 8))
    }

    override func update(_ currentTime: TimeInterval) {
        guard let player else { return }
        player.physicsBody?.velocity = velocity
        arenaScale = max(0.45, arenaScale - 0.00008)
        arenaNode?.xScale = arenaScale
        arenaNode?.yScale = arenaScale
        if let cam = camera {
            let dist: CGFloat = cameraNear ? 40 : 120
            let target = CGPoint(x: player.position.x - cos(angle) * dist, y: player.position.y - sin(angle) * dist)
            cam.position.x += (target.x - cam.position.x) * 0.12
            cam.position.y += (target.y - cam.position.y) * 0.12
        }
        if autoShoot, hypot(velocity.dx, velocity.dy) > 20, currentTime - lastFire > 0.5 { fire() }
    }
}
