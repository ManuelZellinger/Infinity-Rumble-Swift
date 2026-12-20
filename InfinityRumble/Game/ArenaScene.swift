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

    /// Called when match should end (only one left / all eliminated logic).
    var onMatchEnded: ((MatchResults) -> Void)?

    private var rules: GameModeRules { mode.rules }
    private var player: SKNode?
    private var playerAlive = true
    private var leftGear: SKNode?
    private var rightGear: SKNode?
    private var crownNode: SKNode?
    private var coverRoot: SKNode?
    private var splatLayer: SKNode!
    private var bots: [BotEntity] = []
    private var facing: CGFloat = 0
    private var inputForward: CGFloat = 0
    private var inputTurn: CGFloat = 0
    private var arenaNode: SKShapeNode?
    private var arenaScale: CGFloat = 1
    private var lastFire: TimeInterval = 0
    private var knockouts: [String: Int] = ["local": 0]
    private var focusBrakeTimer: TimeInterval = 0
    private var smoothVX: CGFloat = 0
    private var smoothVY: CGFloat = 0
    private var camPos = CGPoint.zero
    private var camRot: CGFloat = 0
    private var matchStart = CACurrentMediaTime()
    private var localName = "Du"
    private var playerColor = SKColor(red: 0.55, green: 0.12, blue: 0.98, alpha: 1)
    private var matchEnded = false
    private var eliminationOrder: [String] = [] // first eliminated = last place

    struct BotEntity {
        let id: String
        let node: SKNode
        var facing: CGFloat
        var buckets: Int
        var alive: Bool
        var color: SKColor
        var knockouts: Int
    }

    func configureLocalName(_ name: String) {
        localName = name.isEmpty ? "Du" : name
    }

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.008, green: 0.01, blue: 0.04, alpha: 1)
        physicsWorld.gravity = .zero
        view.ignoresSiblingOrder = true
        view.preferredFramesPerSecond = 60
        matchStart = CACurrentMediaTime()

        drawFloorGrid()

        splatLayer = SKNode()
        splatLayer.zPosition = -1
        addChild(splatLayer)

        let arena = SKShapeNode(rectOf: CGSize(width: size.width * 0.85, height: size.height * 0.48), cornerRadius: 36)
        arena.strokeColor = SKColor.cyan.withAlphaComponent(0.95)
        arena.lineWidth = 5
        arena.glowWidth = 20
        arena.fillColor = SKColor(red: 0.05, green: 0.1, blue: 0.22, alpha: 0.35)
        arena.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(arena)
        arenaNode = arena

        let inner = SKShapeNode(rectOf: CGSize(width: size.width * 0.82, height: size.height * 0.45), cornerRadius: 32)
        inner.fillColor = SKColor.cyan.withAlphaComponent(0.04)
        inner.strokeColor = .clear
        inner.position = arena.position
        addChild(inner)
        inner.run(.repeatForever(.sequence([
            .fadeAlpha(to: 0.15, duration: 1.6),
            .fadeAlpha(to: 0.04, duration: 1.6)
        ])))

        if rules.usesBlockCover { spawnBlockCover(around: arena.position) }

        let root = SKNode()
        root.position = arena.position
        root.name = "player"
        addChild(root)
        player = root

        let ball = NeonBallFactory.make(radius: 26, teamColor: playerColor, patternId: patternId, faceId: faceId)
        root.addChild(ball)
        NeonBallFactory.pulseHalo(ball)

        // Contact shadow for 3D read
        let shadow = SKShapeNode(ellipseOf: CGSize(width: 40, height: 14))
        shadow.fillColor = SKColor.black.withAlphaComponent(0.35)
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: 0, y: -28)
        shadow.zPosition = -1
        root.addChild(shadow)

        if rules.usesBoxingGloves {
            leftGear = makeGlove(mirrored: false)
            rightGear = makeGlove(mirrored: true)
            leftGear!.position = CGPoint(x: -28, y: 8)
            rightGear!.position = CGPoint(x: 28, y: 8)
            root.addChild(leftGear!); root.addChild(rightGear!)
        } else if rules.usesDualWeapons {
            leftGear = makeWeapon(mirrored: false)
            rightGear = makeWeapon(mirrored: true)
            leftGear!.position = CGPoint(x: -30, y: 6)
            rightGear!.position = CGPoint(x: 30, y: 6)
            root.addChild(leftGear!); root.addChild(rightGear!)
        }

        crownNode = makeCrown()
        crownNode?.position = CGPoint(x: 0, y: 44)
        crownNode?.isHidden = true
        root.addChild(crownNode!)

        root.physicsBody = SKPhysicsBody(circleOfRadius: 26)
        root.physicsBody?.linearDamping = 3.2
        root.physicsBody?.angularDamping = 6
        root.physicsBody?.restitution = 0.28
        root.physicsBody?.friction = 0.15
        root.physicsBody?.allowsRotation = false

        spawnBots(count: 3, near: arena.position)

        let cam = SKCameraNode()
        camera = cam
        addChild(cam)
        camPos = root.position
        cam.position = camPos
    }

    private func drawFloorGrid() {
        let step: CGFloat = 48
        let grid = SKNode()
        grid.zPosition = -10
        for x in stride(from: 0, to: size.width, by: step) {
            let l = SKShapeNode(rectOf: CGSize(width: 1, height: size.height))
            l.fillColor = SKColor.cyan.withAlphaComponent(0.04)
            l.strokeColor = .clear
            l.position = CGPoint(x: x, y: size.height / 2)
            grid.addChild(l)
        }
        for y in stride(from: 0, to: size.height, by: step) {
            let l = SKShapeNode(rectOf: CGSize(width: size.width, height: 1))
            l.fillColor = SKColor.purple.withAlphaComponent(0.03)
            l.strokeColor = .clear
            l.position = CGPoint(x: size.width / 2, y: y)
            grid.addChild(l)
        }
        addChild(grid)
    }

    private func spawnBlockCover(around center: CGPoint) {
        let root = SKNode()
        addChild(root)
        coverRoot = root
        let offsets: [(CGFloat, CGFloat)] = [(-120, 40), (120, -30), (-60, -80), (90, 70), (0, 100), (-140, -50), (50, -110)]
        for (ox, oy) in offsets {
            let stackH = Int.random(in: 2...4)
            for h in 0..<stackH {
                let cube = SKShapeNode(rectOf: CGSize(width: 22, height: 22), cornerRadius: 3)
                // Fake 3D: top face lighter
                cube.fillColor = SKColor(red: 0.22 + CGFloat(h) * 0.04, green: 0.34, blue: 0.58, alpha: 0.95)
                cube.strokeColor = SKColor.cyan.withAlphaComponent(0.55)
                cube.lineWidth = 1.2
                cube.glowWidth = 3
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
            n.position = CGPoint(x: center.x + cos(ang) * 110, y: center.y + sin(ang) * 75)
            let hue = CGFloat(i) / CGFloat(max(count, 1))
            let col = SKColor(hue: hue, saturation: 0.85, brightness: 0.95, alpha: 1)
            let ball = NeonBallFactory.make(radius: 22, teamColor: col, patternId: i, faceId: i)
            n.addChild(ball)
            NeonBallFactory.pulseHalo(ball)
            let shadow = SKShapeNode(ellipseOf: CGSize(width: 34, height: 12))
            shadow.fillColor = SKColor.black.withAlphaComponent(0.3)
            shadow.strokeColor = .clear
            shadow.position = CGPoint(x: 0, y: -24)
            shadow.zPosition = -1
            n.addChild(shadow)
            let label = SKLabelNode(text: name)
            label.fontSize = 11
            label.fontName = "Menlo-Bold"
            label.position = CGPoint(x: 0, y: 36)
            label.fontColor = SKColor.white.withAlphaComponent(0.9)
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
            n.physicsBody?.linearDamping = 2.5
            n.physicsBody?.allowsRotation = false
            addChild(n)
            bots.append(BotEntity(id: name, node: n, facing: ang, buckets: Int.random(in: 0...20), alive: true, color: col, knockouts: 0))
        }
    }

    private func makeGlove(mirrored: Bool) -> SKShapeNode {
        let g = SKShapeNode(circleOfRadius: 11)
        g.fillColor = SKColor(red: 0.15, green: 0.55, blue: 1.0, alpha: 1)
        g.strokeColor = SKColor.white.withAlphaComponent(0.85)
        g.lineWidth = 1.5
        g.glowWidth = 10
        return g
    }

    private func makeWeapon(mirrored: Bool) -> SKNode {
        let n = SKNode()
        let body = SKShapeNode(rectOf: CGSize(width: 18, height: 8), cornerRadius: 2)
        body.fillColor = SKColor(white: 0.18, alpha: 1)
        body.strokeColor = SKColor.cyan
        body.lineWidth = 1.2
        body.glowWidth = 5
        n.addChild(body)
        let barrel = SKShapeNode(rectOf: CGSize(width: 14, height: 4), cornerRadius: 1)
        barrel.fillColor = SKColor(red: 0.95, green: 0.2, blue: 0.35, alpha: 1)
        barrel.position = CGPoint(x: mirrored ? 12 : -12, y: 0)
        barrel.glowWidth = 4
        n.addChild(barrel)
        let core = SKShapeNode(circleOfRadius: 3)
        core.fillColor = .yellow
        core.glowWidth = 8
        core.position = CGPoint(x: mirrored ? 6 : -6, y: 0)
        n.addChild(core)
        return n
    }

    private func makeCrown() -> SKNode {
        let n = SKNode()
        let base = SKShapeNode(rectOf: CGSize(width: 28, height: 8), cornerRadius: 2)
        base.fillColor = SKColor(red: 1, green: 0.78, blue: 0.12, alpha: 1)
        base.strokeColor = .orange
        base.glowWidth = 6
        n.addChild(base)
        for i in -1...1 {
            let tip = SKShapeNode(circleOfRadius: 3.2)
            tip.fillColor = SKColor(red: 1, green: 0.88, blue: 0.25, alpha: 1)
            tip.position = CGPoint(x: CGFloat(i) * 9, y: 11)
            tip.glowWidth = 4
            n.addChild(tip)
        }
        return n
    }

    func setMove(dx: CGFloat, dy: CGFloat) {
        guard playerAlive else { return }
        inputTurn = max(-1, min(1, dx))
        inputForward = max(-1, min(1, dy))
    }

    func fire() {
        guard playerAlive, rules.usesBlaster, let player else { return }
        let now = CACurrentMediaTime()
        guard now - lastFire > 0.16 else { return }
        lastFire = now
        for side in [-1.0, 1.0] as [CGFloat] {
            let bullet = SKShapeNode(circleOfRadius: 4.5)
            bullet.fillColor = mode == .colorFight ? SKColor.magenta : .red
            bullet.glowWidth = 12
            bullet.name = "bullet"
            let ox = cos(facing + .pi / 2) * 14 * side
            let oy = sin(facing + .pi / 2) * 14 * side
            bullet.position = CGPoint(x: player.position.x + ox, y: player.position.y + oy)
            addChild(bullet)
            let dx = cos(facing) * 580, dy = sin(facing) * 580
            // Check bot hits during flight via action
            bullet.run(.sequence([
                .customAction(withDuration: 0.38) { [weak self] node, t in
                    guard let self else { return }
                    let p = node.position
                    node.position = CGPoint(x: p.x + dx * 0.016, y: p.y + dy * 0.016)
                    self.checkBulletHit(at: node.position, fromLocal: true)
                },
                .fadeOut(withDuration: 0.08),
                .removeFromParent()
            ]))
        }
        if tracersEnabled {
            let path = CGMutablePath()
            path.move(to: player.position)
            let mid = CGPoint(x: player.position.x + cos(facing) * 95 + sin(facing) * 18,
                             y: player.position.y + sin(facing) * 95 - cos(facing) * 18)
            let end = CGPoint(x: player.position.x + cos(facing) * 220, y: player.position.y + sin(facing) * 220)
            path.addQuadCurve(to: end, control: mid)
            let tr = SKShapeNode(path: path)
            tr.strokeColor = SKColor.red.withAlphaComponent(0.8)
            tr.lineWidth = 3.5
            tr.glowWidth = 14
            addChild(tr)
            tr.run(.sequence([.fadeOut(withDuration: 0.28), .removeFromParent()]))
        }
        spawnMuzzleFX(at: player.position)
        player.physicsBody?.applyImpulse(CGVector(dx: -cos(facing) * 7, dy: -sin(facing) * 7))
        animateWeapons()
    }

    private func checkBulletHit(at point: CGPoint, fromLocal: Bool) {
        for i in bots.indices where bots[i].alive {
            let d = hypot(bots[i].node.position.x - point.x, bots[i].node.position.y - point.y)
            if d < 28 {
                if fromLocal { knockouts["local", default: 0] += 1 }
                eliminateBot(at: i)
                return
            }
        }
    }

    func shove() {
        guard playerAlive, rules.usesBoxingGloves, let player else { return }
        animateWeapons()
        player.physicsBody?.applyImpulse(CGVector(dx: cos(facing) * 32, dy: sin(facing) * 32))
        // Nearby bot knock
        for i in bots.indices where bots[i].alive {
            let d = hypot(bots[i].node.position.x - player.position.x, bots[i].node.position.y - player.position.y)
            if d < 55 {
                bots[i].node.physicsBody?.applyImpulse(CGVector(dx: cos(facing) * 40, dy: sin(facing) * 40))
                knockouts["local", default: 0] += 1
                crownNode?.isHidden = false
            }
        }
        spawnImpactFX(at: player.position)
    }

    private func eliminateBot(at index: Int) {
        guard bots[index].alive else { return }
        bots[index].alive = false
        let pos = bots[index].node.position
        let col = bots[index].color
        let id = bots[index].id
        eliminationOrder.append(id)
        DeathFX.explode(at: pos, color: col, in: self, splatParent: splatLayer, radius: 22)
        bots[index].node.removeFromParent()
        checkEndCondition()
    }

    private func eliminatePlayer() {
        guard playerAlive, let player else { return }
        playerAlive = false
        eliminationOrder.append("local")
        DeathFX.explode(at: player.position, color: playerColor, in: self, splatParent: splatLayer, radius: 26)
        player.removeFromParent()
        self.player = nil
        inputForward = 0
        inputTurn = 0
        checkEndCondition()
    }

    private func checkEndCondition() {
        guard !matchEnded else { return }
        let botsAlive = bots.filter(\.alive).count
        let aliveCount = (playerAlive ? 1 : 0) + botsAlive
        // Box / shoot: last one standing ends match
        if mode == .box || mode == .block {
            if aliveCount <= 1 {
                endMatch()
            }
        }
    }

    func forceEndMatch() {
        endMatch()
    }

    private func endMatch() {
        guard !matchEnded else { return }
        matchEnded = true

        // Build places: still alive first, then reverse elimination order
        var stillAlive: [(String, Bool)] = []
        if playerAlive { stillAlive.append(("local", false)) }
        for b in bots where b.alive { stillAlive.append((b.id, true)) }

        var placeList: [String] = stillAlive.map(\.0)
        // eliminations: last eliminated = best among dead
        for id in eliminationOrder.reversed() {
            if !placeList.contains(id) { placeList.append(id) }
        }

        let koLocal = knockouts["local", default: 0]
        let maxKO = max(koLocal, bots.map(\.knockouts).max() ?? 0)

        var entries: [PlayerMatchStats] = []
        for (idx, id) in placeList.enumerated() {
            let place = idx + 1
            if id == "local" {
                let king = koLocal >= maxKO && koLocal > 0
                let delta: Int
                switch mode {
                case .box:
                    delta = PaintReward.box(lastAlivePlace: place, knockoutKing: king)
                case .block:
                    delta = PaintReward.solo(place: place)
                case .colorFight:
                    delta = PaintReward.colorFight(originalTeamRank: place)
                }
                entries.append(PlayerMatchStats(
                    id: "local", name: localName, isBot: false, place: place,
                    knockouts: koLocal, alive: playerAlive, paintDelta: delta,
                    team: 0, colorHex: "#8C1FFA"
                ))
            } else if let bot = bots.first(where: { $0.id == id }) {
                entries.append(PlayerMatchStats(
                    id: bot.id, name: bot.id, isBot: true, place: place,
                    knockouts: bot.knockouts, alive: bot.alive, paintDelta: 0,
                    team: nil, colorHex: "#FF00AA"
                ))
            }
        }

        let duration = Int(CACurrentMediaTime() - matchStart)
        let results = MatchResults(mode: mode, entries: entries, durationSeconds: duration)
        onMatchEnded?(results)
    }

    private func animateWeapons() {
        leftGear?.run(.sequence([.moveBy(x: -5, y: 10, duration: 0.045), .moveBy(x: 5, y: -10, duration: 0.07)]))
        rightGear?.run(.sequence([.moveBy(x: 5, y: 10, duration: 0.045), .moveBy(x: -5, y: -10, duration: 0.07)]))
    }

    private func spawnMuzzleFX(at p: CGPoint) {
        for _ in 0..<8 {
            let s = SKShapeNode(circleOfRadius: CGFloat.random(in: 2...6))
            s.fillColor = SKColor(red: 1, green: CGFloat.random(in: 0.35...0.95), blue: 0.08, alpha: 1)
            s.glowWidth = 8
            s.position = p
            addChild(s)
            let dx = CGFloat.random(in: -50...50), dy = CGFloat.random(in: -50...50)
            s.run(.sequence([.group([.moveBy(x: dx, y: dy, duration: 0.22), .fadeOut(withDuration: 0.22)]), .removeFromParent()]))
        }
    }

    private func spawnImpactFX(at p: CGPoint) {
        let ring = SKShapeNode(circleOfRadius: 10)
        ring.strokeColor = .cyan
        ring.lineWidth = 3.5
        ring.fillColor = .clear
        ring.glowWidth = 12
        ring.position = p
        addChild(ring)
        ring.run(.sequence([.group([.scale(to: 3.2, duration: 0.28), .fadeOut(withDuration: 0.28)]), .removeFromParent()]))
    }

    override func update(_ currentTime: TimeInterval) {
        guard !matchEnded else { return }

        if playerAlive, let player {
            facing += inputTurn * 0.085
            player.zRotation = facing - .pi / 2

            if autoFocus {
                if abs(inputTurn) < 0.08 { inputTurn *= 0.9 }
                focusBrakeTimer += 1 / 60
                if focusBrakeTimer > 2.4, abs(inputForward) > 0.5 {
                    inputForward *= 0.82
                    focusBrakeTimer = 0
                }
            }

            let targetSpeed: CGFloat = 310
            let tvx = cos(facing) * inputForward * targetSpeed
            let tvy = sin(facing) * inputForward * targetSpeed
            smoothVX += (tvx - smoothVX) * 0.22
            smoothVY += (tvy - smoothVY) * 0.22
            player.physicsBody?.velocity = CGVector(dx: smoothVX, dy: smoothVY)

            // Fall off in box mode = death + splat
            if rules.canFallOff, let arena = arenaNode {
                let halfW = (size.width * 0.85 * arenaScale) / 2
                let halfH = (size.height * 0.48 * arenaScale) / 2
                if abs(player.position.x - arena.position.x) > halfW || abs(player.position.y - arena.position.y) > halfH {
                    eliminatePlayer()
                }
            }

            if let cam = camera {
                let dist: CGFloat = cameraNear ? 55 : 140
                let target = CGPoint(
                    x: player.position.x - cos(facing) * dist,
                    y: player.position.y - sin(facing) * dist
                )
                camPos.x += (target.x - camPos.x) * 0.16
                camPos.y += (target.y - camPos.y) * 0.16
                cam.position = camPos
                let targetRot = facing - .pi / 2
                camRot += (targetRot - camRot) * 0.1
                cam.zRotation = camRot
            }

            if autoShoot, rules.usesBlaster, abs(inputForward) > 0.2, currentTime - lastFire > 0.48 {
                fire()
            }
        }

        if rules.shrinksArena {
            arenaScale = max(rules.minArenaScale, arenaScale - 0.000065)
            arenaNode?.xScale = arenaScale
            arenaNode?.yScale = arenaScale
            coverRoot?.setScale(arenaScale)
        }

        // Bots move + can fall in box mode
        for i in bots.indices where bots[i].alive {
            bots[i].facing += CGFloat.random(in: -0.05...0.05)
            let sp: CGFloat = 70 + CGFloat(i) * 8
            bots[i].node.physicsBody?.velocity = CGVector(
                dx: cos(bots[i].facing) * sp,
                dy: sin(bots[i].facing) * sp
            )
            bots[i].node.zRotation = bots[i].facing - .pi / 2

            if rules.canFallOff, let arena = arenaNode {
                let halfW = (size.width * 0.85 * arenaScale) / 2
                let halfH = (size.height * 0.48 * arenaScale) / 2
                let p = bots[i].node.position
                if abs(p.x - arena.position.x) > halfW || abs(p.y - arena.position.y) > halfH {
                    eliminateBot(at: i)
                }
            }
        }
    }
}
