import SpriteKit
import QuartzCore

/// 2.5D neon arena — direction-locked roll, mode rules, gloves, crown, autofocus.
final class ArenaScene: SKScene {
    // Settings
    var autoFocus = true
    var autoShoot = false
    var tracersEnabled = true
    var cameraNear = true
    var faceId = 0
    var patternId = 0
    var mode: GameModeID = .box

    private var rules: GameModeRules { mode.rules }
    private var player: SKNode?
    private var ballBody: SKShapeNode?
    private var leftGlove: SKShapeNode?
    private var rightGlove: SKShapeNode?
    private var crownNode: SKNode?
    private var velocity = CGVector.zero
    private var facing: CGFloat = 0          // radians — only roll this way
    private var inputForward: CGFloat = 0   // -1...1 throttle along facing
    private var inputTurn: CGFloat = 0      // turn rate
    private var arenaNode: SKShapeNode?
    private var arenaScale: CGFloat = 1
    private var lastFire: TimeInterval = 0
    private var knockouts: [String: Int] = ["local": 0]
    private var crownHolder = "local"
    private var focusBrakeTimer: TimeInterval = 0

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.01, green: 0.01, blue: 0.04, alpha: 1)
        physicsWorld.gravity = .zero
        physicsWorld.speed = 1

        let arena = SKShapeNode(rectOf: CGSize(width: size.width * 0.85, height: size.height * 0.48), cornerRadius: 32)
        arena.strokeColor = SKColor.cyan.withAlphaComponent(0.85)
        arena.lineWidth = 4
        arena.glowWidth = 12
        arena.fillColor = SKColor(red: 0.05, green: 0.08, blue: 0.18, alpha: 0.35)
        arena.position = CGPoint(x: size.width / 2, y: size.height / 2)
        arena.name = "arena"
        addChild(arena)
        arenaNode = arena

        let root = SKNode()
        root.position = arena.position
        root.name = "player"
        addChild(root)
        player = root

        // 3D-ish ball: layered circles + specular
        let ball = makeBallNode(radius: 26)
        root.addChild(ball)
        ballBody = ball

        if rules.usesBoxingGloves {
            leftGlove = makeGlove(mirrored: false)
            rightGlove = makeGlove(mirrored: true)
            leftGlove!.position = CGPoint(x: -28, y: 8)
            rightGlove!.position = CGPoint(x: 28, y: 8)
            root.addChild(leftGlove!)
            root.addChild(rightGlove!)
        }

        crownNode = makeCrown()
        crownNode?.position = CGPoint(x: 0, y: 42)
        crownNode?.isHidden = true
        root.addChild(crownNode!)

        root.physicsBody = SKPhysicsBody(circleOfRadius: 26)
        root.physicsBody?.allowsRotation = true
        root.physicsBody?.linearDamping = 2.4
        root.physicsBody?.angularDamping = 4
        root.physicsBody?.restitution = 0.35
        root.physicsBody?.friction = 0.2

        let cam = SKCameraNode()
        camera = cam
        addChild(cam)
        cam.position = root.position
    }

    // MARK: - Visual builders (logo-like face + chrome gloves)

    private func makeBallNode(radius: CGFloat) -> SKShapeNode {
        let ball = SKShapeNode(circleOfRadius: radius)
        ball.fillColor = SKColor(red: 0.55, green: 0.1, blue: 0.95, alpha: 1)
        ball.strokeColor = SKColor.white.withAlphaComponent(0.9)
        ball.lineWidth = 2
        ball.glowWidth = 16

        // dark visor face (logo style)
        let visor = SKShapeNode(rectOf: CGSize(width: radius * 1.15, height: radius * 0.55), cornerRadius: 6)
        visor.fillColor = SKColor(white: 0.05, alpha: 0.95)
        visor.strokeColor = .clear
        visor.position = CGPoint(x: 0, y: radius * 0.08)
        ball.addChild(visor)

        let eyeL = SKShapeNode(rectOf: CGSize(width: 7, height: 4), cornerRadius: 1)
        eyeL.fillColor = SKColor.cyan
        eyeL.glowWidth = 4
        eyeL.position = CGPoint(x: -8, y: radius * 0.12)
        ball.addChild(eyeL)
        let eyeR = SKShapeNode(rectOf: CGSize(width: 7, height: 4), cornerRadius: 1)
        eyeR.fillColor = SKColor.cyan
        eyeR.glowWidth = 4
        eyeR.position = CGPoint(x: 8, y: radius * 0.12)
        ball.addChild(eyeR)

        let mouth = SKShapeNode(rectOf: CGSize(width: 10, height: 2), cornerRadius: 1)
        mouth.fillColor = SKColor.white.withAlphaComponent(0.85)
        mouth.position = CGPoint(x: 0, y: -2)
        ball.addChild(mouth)

        // specular highlight (fake 3D)
        let spec = SKShapeNode(ellipseOf: CGSize(width: radius * 0.55, height: radius * 0.28))
        spec.fillColor = SKColor.white.withAlphaComponent(0.35)
        spec.strokeColor = .clear
        spec.position = CGPoint(x: -radius * 0.25, y: radius * 0.35)
        ball.addChild(spec)

        // pattern rings
        for i in 0..<(patternId % 4 + 1) {
            let ring = SKShapeNode(circleOfRadius: radius * (0.4 + CGFloat(i) * 0.15))
            ring.strokeColor = SKColor.white.withAlphaComponent(0.2)
            ring.lineWidth = 1
            ring.fillColor = .clear
            ball.addChild(ring)
        }
        return ball
    }

    private func makeGlove(mirrored: Bool) -> SKShapeNode {
        let g = SKShapeNode(circleOfRadius: 11)
        g.fillColor = SKColor(red: 0.15, green: 0.55, blue: 1.0, alpha: 1)
        g.strokeColor = SKColor.white.withAlphaComponent(0.8)
        g.lineWidth = 1.5
        g.glowWidth = 8
        let s = SKShapeNode(ellipseOf: CGSize(width: 8, height: 4))
        s.fillColor = SKColor.white.withAlphaComponent(0.4)
        s.strokeColor = .clear
        s.position = CGPoint(x: mirrored ? 2 : -2, y: 3)
        g.addChild(s)
        return g
    }

    private func makeCrown() -> SKNode {
        let n = SKNode()
        let base = SKShapeNode(rectOf: CGSize(width: 28, height: 8), cornerRadius: 2)
        base.fillColor = SKColor(red: 1, green: 0.75, blue: 0.1, alpha: 1)
        base.strokeColor = SKColor.orange
        base.glowWidth = 4
        n.addChild(base)
        for i in -1...1 {
            let tip = SKShapeNode(circleOfRadius: 3)
            tip.fillColor = SKColor(red: 1, green: 0.85, blue: 0.2, alpha: 1)
            tip.position = CGPoint(x: CGFloat(i) * 9, y: 10)
            tip.glowWidth = 3
            n.addChild(tip)
        }
        return n
    }

    // MARK: - Input (device-agnostic)
    /// dx = turn, dy = forward throttle (stick y). Direction-lock: only move along facing.
    func setMove(dx: CGFloat, dy: CGFloat) {
        inputTurn = max(-1, min(1, dx))
        inputForward = max(-1, min(1, dy))
    }

    func fire() {
        guard rules.usesBlaster, let player else { return }
        let now = CACurrentMediaTime()
        guard now - lastFire > 0.22 else { return }
        lastFire = now
        let bullet = SKShapeNode(circleOfRadius: 5)
        bullet.fillColor = mode == .colorFight ? (ballBody?.fillColor ?? .cyan) : .red
        bullet.glowWidth = 8
        bullet.position = player.position
        addChild(bullet)
        let dx = cos(facing) * 540, dy = sin(facing) * 540
        bullet.run(.sequence([.move(by: CGVector(dx: dx, dy: dy), duration: 0.42), .fadeOut(withDuration: 0.08), .removeFromParent()]))
        if tracersEnabled {
            let path = CGMutablePath()
            path.move(to: player.position)
            let mid = CGPoint(x: player.position.x + cos(facing) * 90 + sin(facing) * 16,
                             y: player.position.y + sin(facing) * 90 - cos(facing) * 16)
            let end = CGPoint(x: player.position.x + cos(facing) * 210, y: player.position.y + sin(facing) * 210)
            path.addQuadCurve(to: end, control: mid)
            let tr = SKShapeNode(path: path)
            tr.strokeColor = SKColor.red.withAlphaComponent(0.8)
            tr.lineWidth = 3
            tr.glowWidth = 10
            addChild(tr)
            tr.run(.sequence([.fadeOut(withDuration: 0.32), .removeFromParent()]))
        }
        // recoil along -facing
        player.physicsBody?.applyImpulse(CGVector(dx: -cos(facing) * 10, dy: -sin(facing) * 10))
        punchGloves()
    }

    func shove() {
        guard rules.usesBoxingGloves, let player else { return }
        punchGloves()
        // forward shove impulse
        player.physicsBody?.applyImpulse(CGVector(dx: cos(facing) * 28, dy: sin(facing) * 28))
        knockouts["local", default: 0] += 1
        updateCrown()
    }

    private func punchGloves() {
        guard let l = leftGlove, let r = rightGlove else { return }
        l.run(.sequence([.moveBy(x: -6, y: 10, duration: 0.06), .moveBy(x: 6, y: -10, duration: 0.08)]))
        r.run(.sequence([.moveBy(x: 6, y: 10, duration: 0.06), .moveBy(x: -6, y: -10, duration: 0.08)]))
    }

    private func updateCrown() {
        let best = knockouts.max(by: { $0.value < $1.value })
        crownHolder = best?.key ?? "local"
        crownNode?.isHidden = !(crownHolder == "local" && (best?.value ?? 0) > 0)
    }

    override func update(_ currentTime: TimeInterval) {
        guard let player else { return }

        // Turn
        facing += inputTurn * 0.09
        player.zRotation = facing - .pi / 2

        // Autofocus: gentle straighten + occasional brake
        if autoFocus {
            // slight damp on sideways residual
            if abs(inputTurn) < 0.08 {
                inputTurn *= 0.92
            }
            focusBrakeTimer += 1 / 60
            if focusBrakeTimer > 2.5, abs(inputForward) > 0.5 {
                inputForward *= 0.85
                focusBrakeTimer = 0
            }
        }

        // Direction-locked velocity: only along facing
        let speed: CGFloat = 300
        let vx = cos(facing) * inputForward * speed
        let vy = sin(facing) * inputForward * speed
        player.physicsBody?.velocity = CGVector(dx: vx, dy: vy)

        // Arena shrink
        if rules.shrinksArena {
            let minS = rules.minArenaScale
            arenaScale = max(minS, arenaScale - 0.00007)
            arenaNode?.xScale = arenaScale
            arenaNode?.yScale = arenaScale
        }

        // Fall off (box only)
        if rules.canFallOff, let arena = arenaNode {
            let halfW = (size.width * 0.85 * arenaScale) / 2
            let halfH = (size.height * 0.48 * arenaScale) / 2
            let dx = abs(player.position.x - arena.position.x)
            let dy = abs(player.position.y - arena.position.y)
            if dx > halfW || dy > halfH {
                player.alpha = 0.3
                // eliminated — soft respawn edge for solo test
                player.position = arena.position
                player.alpha = 1
            }
        }

        // Camera follows facing
        if let cam = camera {
            let dist: CGFloat = cameraNear ? 50 : 130
            let target = CGPoint(x: player.position.x - cos(facing) * dist,
                                y: player.position.y - sin(facing) * dist)
            cam.position.x += (target.x - cam.position.x) * 0.14
            cam.position.y += (target.y - cam.position.y) * 0.14
            cam.zRotation += ((facing - .pi / 2) - cam.zRotation) * 0.08
        }

        if autoShoot, rules.usesBlaster, abs(inputForward) > 0.2, currentTime - lastFire > 0.55 {
            fire()
        }
    }
}
