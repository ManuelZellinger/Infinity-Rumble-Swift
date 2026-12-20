import SpriteKit
import QuartzCore

final class ArenaScene: SKScene {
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
    private var leftGear: SKNode?
    private var rightGear: SKNode?
    private var crownNode: SKNode?
    private var coverRoot: SKNode?
    private var bots: [BotEntity] = []
    private var facing: CGFloat = 0
    private var inputForward: CGFloat = 0
    private var inputTurn: CGFloat = 0
    private var arenaNode: SKShapeNode?
    private var arenaScale: CGFloat = 1
    private var lastFire: TimeInterval = 0
    private var knockouts: [String: Int] = ["local": 0]
    private var crownHolder = "local"
    private var focusBrakeTimer: TimeInterval = 0
    private var particleCooldown: TimeInterval = 0

    struct BotEntity {
        let id: String
        let node: SKNode
        var facing: CGFloat
        var buckets: Int
    }

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.01, green: 0.01, blue: 0.05, alpha: 1)
        physicsWorld.gravity = .zero

        let arena = SKShapeNode(rectOf: CGSize(width: size.width * 0.85, height: size.height * 0.48), cornerRadius: 32)
        arena.strokeColor = SKColor.cyan.withAlphaComponent(0.9)
        arena.lineWidth = 4
        arena.glowWidth = 14
        arena.fillColor = SKColor(red: 0.04, green: 0.07, blue: 0.16, alpha: 0.4)
        arena.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(arena)
        arenaNode = arena

        if rules.usesBlockCover {
            spawnBlockCover(around: arena.position)
        }

        let root = SKNode()
        root.position = arena.position
        root.name = "player"
        addChild(root)
        player = root

        let ball = makeBallNode(radius: 26)
        root.addChild(ball)
        ballBody = ball

        if rules.usesBoxingGloves {
            leftGear = makeGlove(mirrored: false)
            rightGear = makeGlove(mirrored: true)
            leftGear!.position = CGPoint(x: -28, y: 8)
            rightGear!.position = CGPoint(x: 28, y: 8)
            root.addChild(leftGear!)
            root.addChild(rightGear!)
        } else if rules.usesDualWeapons {
            leftGear = makeWeapon(mirrored: false)
            rightGear = makeWeapon(mirrored: true)
            leftGear!.position = CGPoint(x: -30, y: 6)
            rightGear!.position = CGPoint(x: 30, y: 6)
            root.addChild(leftGear!)
            root.addChild(rightGear!)
        }

        crownNode = makeCrown()
        crownNode?.position = CGPoint(x: 0, y: 42)
        crownNode?.isHidden = true
        root.addChild(crownNode!)

        root.physicsBody = SKPhysicsBody(circleOfRadius: 26)
        root.physicsBody?.linearDamping = 2.4
        root.physicsBody?.angularDamping = 4
        root.physicsBody?.restitution = 0.35

        spawnBots(count: 3, near: arena.position)

        let cam = SKCameraNode()
        camera = cam
        addChild(cam)
        cam.position = root.position
    }

    private func spawnBlockCover(around center: CGPoint) {
        let root = SKNode()
        root.name = "cover"
        addChild(root)
        coverRoot = root
        let offsets: [(CGFloat, CGFloat)] = [
            (-120, 40), (120, -30), (-60, -80), (90, 70), (0, 100), (-140, -50)
        ]
        for (ox, oy) in offsets {
            let stackH = Int.random(in: 2...4)
            for h in 0..<stackH {
                let cube = SKShapeNode(rectOf: CGSize(width: 22, height: 22), cornerRadius: 3)
                cube.fillColor = SKColor(red: 0.25, green: 0.35, blue: 0.55, alpha: 0.95)
                cube.strokeColor = SKColor.cyan.withAlphaComponent(0.5)
                cube.lineWidth = 1
                cube.glowWidth = 2
                cube.position = CGPoint(x: center.x + ox, y: center.y + oy + CGFloat(h) * 22)
                cube.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 22, height: 22))
                cube.physicsBody?.isDynamic = false
                root.addChild(cube)
            }
        }
    }

    private func spawnBots(count: Int, near center: CGPoint) {
        let names = BotNames.pick(count: count)
        for (i, name) in names.enumerated() {
            let n = SKNode()
            let ang = CGFloat(i) / CGFloat(count) * .pi * 2
            n.position = CGPoint(x: center.x + cos(ang) * 100, y: center.y + sin(ang) * 70)
            let b = makeBallNode(radius: 22)
            b.fillColor = SKColor(hue: CGFloat(i) / CGFloat(count), saturation: 0.85, brightness: 0.95, alpha: 1)
            n.addChild(b)
            let label = SKLabelNode(text: name)
            label.fontSize = 11
            label.fontName = "Menlo-Bold"
            label.position = CGPoint(x: 0, y: 34)
            label.fontColor = .white
            n.addChild(label)
            if rules.usesDualWeapons {
                let w1 = makeWeapon(mirrored: false); w1.setScale(0.85); w1.position = CGPoint(x: -24, y: 4)
                let w2 = makeWeapon(mirrored: true); w2.setScale(0.85); w2.position = CGPoint(x: 24, y: 4)
                n.addChild(w1); n.addChild(w2)
            } else if rules.usesBoxingGloves {
                let g1 = makeGlove(mirrored: false); g1.setScale(0.85); g1.position = CGPoint(x: -22, y: 6)
                let g2 = makeGlove(mirrored: true); g2.setScale(0.85); g2.position = CGPoint(x: 22, y: 6)
                n.addChild(g1); n.addChild(g2)
            }
            n.physicsBody = SKPhysicsBody(circleOfRadius: 22)
            n.physicsBody?.linearDamping = 2
            addChild(n)
            bots.append(BotEntity(id: name, node: n, facing: ang, buckets: Int.random(in: 0...20)))
        }
    }

    private func makeBallNode(radius: CGFloat) -> SKShapeNode {
        let ball = SKShapeNode(circleOfRadius: radius)
        ball.fillColor = SKColor(red: 0.55, green: 0.1, blue: 0.95, alpha: 1)
        ball.strokeColor = SKColor.white.withAlphaComponent(0.9)
        ball.lineWidth = 2
        ball.glowWidth = 16
        let visor = SKShapeNode(rectOf: CGSize(width: radius * 1.15, height: radius * 0.55), cornerRadius: 6)
        visor.fillColor = SKColor(white: 0.05, alpha: 0.95)
        visor.strokeColor = .clear
        visor.position = CGPoint(x: 0, y: radius * 0.08)
        ball.addChild(visor)
        for sx in [-8.0, 8.0] {
            let eye = SKShapeNode(rectOf: CGSize(width: 7, height: 4), cornerRadius: 1)
            eye.fillColor = .cyan
            eye.glowWidth = 4
            eye.position = CGPoint(x: sx, y: Double(radius) * 0.12)
            ball.addChild(eye)
        }
        let mouth = SKShapeNode(rectOf: CGSize(width: 10, height: 2), cornerRadius: 1)
        mouth.fillColor = SKColor.white.withAlphaComponent(0.85)
        mouth.position = CGPoint(x: 0, y: -2)
        ball.addChild(mouth)
        let spec = SKShapeNode(ellipseOf: CGSize(width: radius * 0.55, height: radius * 0.28))
        spec.fillColor = SKColor.white.withAlphaComponent(0.35)
        spec.strokeColor = .clear
        spec.position = CGPoint(x: -radius * 0.25, y: radius * 0.35)
        ball.addChild(spec)
        return ball
    }

    private func makeGlove(mirrored: Bool) -> SKShapeNode {
        let g = SKShapeNode(circleOfRadius: 11)
        g.fillColor = SKColor(red: 0.15, green: 0.55, blue: 1.0, alpha: 1)
        g.strokeColor = SKColor.white.withAlphaComponent(0.8)
        g.lineWidth = 1.5
        g.glowWidth = 8
        return g
    }

    /// Dual blaster / gun for shoot mode
    private func makeWeapon(mirrored: Bool) -> SKNode {
        let n = SKNode()
        let body = SKShapeNode(rectOf: CGSize(width: 18, height: 8), cornerRadius: 2)
        body.fillColor = SKColor(white: 0.2, alpha: 1)
        body.strokeColor = SKColor.cyan
        body.lineWidth = 1
        body.glowWidth = 4
        n.addChild(body)
        let barrel = SKShapeNode(rectOf: CGSize(width: 14, height: 4), cornerRadius: 1)
        barrel.fillColor = SKColor(red: 0.9, green: 0.2, blue: 0.3, alpha: 1)
        barrel.position = CGPoint(x: mirrored ? 12 : -12, y: 0)
        barrel.glowWidth = 3
        n.addChild(barrel)
        let core = SKShapeNode(circleOfRadius: 3)
        core.fillColor = .yellow
        core.glowWidth = 6
        core.position = CGPoint(x: mirrored ? 6 : -6, y: 0)
        n.addChild(core)
        return n
    }

    private func makeCrown() -> SKNode {
        let n = SKNode()
        let base = SKShapeNode(rectOf: CGSize(width: 28, height: 8), cornerRadius: 2)
        base.fillColor = SKColor(red: 1, green: 0.75, blue: 0.1, alpha: 1)
        base.strokeColor = .orange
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

    func setMove(dx: CGFloat, dy: CGFloat) {
        inputTurn = max(-1, min(1, dx))
        inputForward = max(-1, min(1, dy))
    }

    func fire() {
        guard rules.usesBlaster, let player else { return }
        let now = CACurrentMediaTime()
        guard now - lastFire > 0.18 else { return }
        lastFire = now
        // dual muzzle flashes
        for side in [-1.0, 1.0] as [CGFloat] {
            let bullet = SKShapeNode(circleOfRadius: 4)
            bullet.fillColor = mode == .colorFight ? (ballBody?.fillColor ?? .cyan) : .red
            bullet.glowWidth = 10
            let ox = cos(facing + .pi / 2) * 12 * side
            let oy = sin(facing + .pi / 2) * 12 * side
            bullet.position = CGPoint(x: player.position.x + ox, y: player.position.y + oy)
            addChild(bullet)
            let dx = cos(facing) * 560, dy = sin(facing) * 560
            bullet.run(.sequence([.move(by: CGVector(dx: dx, dy: dy), duration: 0.4), .fadeOut(withDuration: 0.08), .removeFromParent()]))
        }
        if tracersEnabled {
            let path = CGMutablePath()
            path.move(to: player.position)
            let mid = CGPoint(x: player.position.x + cos(facing) * 90 + sin(facing) * 16,
                             y: player.position.y + sin(facing) * 90 - cos(facing) * 16)
            let end = CGPoint(x: player.position.x + cos(facing) * 210, y: player.position.y + sin(facing) * 210)
            path.addQuadCurve(to: end, control: mid)
            let tr = SKShapeNode(path: path)
            tr.strokeColor = SKColor.red.withAlphaComponent(0.75)
            tr.lineWidth = 3
            tr.glowWidth = 12
            addChild(tr)
            tr.run(.sequence([.fadeOut(withDuration: 0.3), .removeFromParent()]))
        }
        spawnMuzzleFX(at: player.position)
        player.physicsBody?.applyImpulse(CGVector(dx: -cos(facing) * 8, dy: -sin(facing) * 8))
        animateWeapons()
    }

    func shove() {
        guard rules.usesBoxingGloves, let player else { return }
        animateWeapons()
        player.physicsBody?.applyImpulse(CGVector(dx: cos(facing) * 28, dy: sin(facing) * 28))
        knockouts["local", default: 0] += 1
        updateCrown()
        spawnImpactFX(at: player.position)
    }

    private func animateWeapons() {
        leftGear?.run(.sequence([.moveBy(x: -4, y: 8, duration: 0.05), .moveBy(x: 4, y: -8, duration: 0.07)]))
        rightGear?.run(.sequence([.moveBy(x: 4, y: 8, duration: 0.05), .moveBy(x: -4, y: -8, duration: 0.07)]))
    }

    private func spawnMuzzleFX(at p: CGPoint) {
        for _ in 0..<6 {
            let s = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...5))
            s.fillColor = SKColor(red: 1, green: CGFloat.random(in: 0.4...0.9), blue: 0.1, alpha: 1)
            s.glowWidth = 6
            s.position = p
            addChild(s)
            let dx = CGFloat.random(in: -40...40), dy = CGFloat.random(in: -40...40)
            s.run(.sequence([.group([.moveBy(x: dx, y: dy, duration: 0.25), .fadeOut(withDuration: 0.25)]), .removeFromParent()]))
        }
    }

    private func spawnImpactFX(at p: CGPoint) {
        let ring = SKShapeNode(circleOfRadius: 8)
        ring.strokeColor = .cyan
        ring.lineWidth = 3
        ring.fillColor = .clear
        ring.glowWidth = 8
        ring.position = p
        addChild(ring)
        ring.run(.sequence([.group([.scale(to: 3, duration: 0.3), .fadeOut(withDuration: 0.3)]), .removeFromParent()]))
    }

    private func updateCrown() {
        let best = knockouts.max(by: { $0.value < $1.value })
        crownHolder = best?.key ?? "local"
        crownNode?.isHidden = !(crownHolder == "local" && (best?.value ?? 0) > 0)
    }

    override func update(_ currentTime: TimeInterval) {
        guard let player else { return }
        facing += inputTurn * 0.09
        player.zRotation = facing - .pi / 2

        if autoFocus {
            if abs(inputTurn) < 0.08 { inputTurn *= 0.92 }
            focusBrakeTimer += 1 / 60
            if focusBrakeTimer > 2.5, abs(inputForward) > 0.5 {
                inputForward *= 0.85
                focusBrakeTimer = 0
            }
        }

        let speed: CGFloat = 300
        player.physicsBody?.velocity = CGVector(dx: cos(facing) * inputForward * speed,
                                                dy: sin(facing) * inputForward * speed)

        if rules.shrinksArena {
            arenaScale = max(rules.minArenaScale, arenaScale - 0.00007)
            arenaNode?.xScale = arenaScale
            arenaNode?.yScale = arenaScale
            coverRoot?.setScale(arenaScale)
        }

        if rules.canFallOff, let arena = arenaNode {
            let halfW = (size.width * 0.85 * arenaScale) / 2
            let halfH = (size.height * 0.48 * arenaScale) / 2
            if abs(player.position.x - arena.position.x) > halfW || abs(player.position.y - arena.position.y) > halfH {
                player.position = arena.position
            }
        }

        // simple bot wander
        for i in bots.indices {
            bots[i].facing += CGFloat.random(in: -0.04...0.04)
            let sp: CGFloat = 80
            bots[i].node.physicsBody?.velocity = CGVector(
                dx: cos(bots[i].facing) * sp,
                dy: sin(bots[i].facing) * sp
            )
            bots[i].node.zRotation = bots[i].facing - .pi / 2
        }

        if let cam = camera {
            let dist: CGFloat = cameraNear ? 50 : 130
            let target = CGPoint(x: player.position.x - cos(facing) * dist,
                                y: player.position.y - sin(facing) * dist)
            cam.position.x += (target.x - cam.position.x) * 0.14
            cam.position.y += (target.y - cam.position.y) * 0.14
            cam.zRotation += ((facing - .pi / 2) - cam.zRotation) * 0.08
        }

        if autoShoot, rules.usesBlaster, abs(inputForward) > 0.2, currentTime - lastFire > 0.5 {
            fire()
        }
    }
}
