import SpriteKit

/// Rolling body + fixed face (billboard) + emote layers.
enum NeonBallFactory {

    static func make(
        radius: CGFloat,
        teamColor: SKColor,
        patternId: Int = 0,
        faceId: Int = 0,
        angry: Bool = true,
        emoteStyle: String = "neutral"
    ) -> SKNode {
        let root = SKNode()
        root.name = "neonBall"

        // Contact shadow
        let shadow = SKShapeNode(ellipseOf: CGSize(width: radius * 1.55, height: radius * 0.42))
        shadow.fillColor = SKColor.black.withAlphaComponent(0.4)
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: 0, y: -radius * 1.05)
        shadow.zPosition = -2
        shadow.name = "shadow"
        root.addChild(shadow)

        // Spin group — rolls with movement; face stays outside
        let spin = SKNode()
        spin.name = "spinBody"
        root.addChild(spin)

        let halo = SKShapeNode(circleOfRadius: radius * 1.38)
        halo.fillColor = teamColor.withAlphaComponent(0.1)
        halo.strokeColor = teamColor.withAlphaComponent(0.55)
        halo.lineWidth = 2.5
        halo.glowWidth = 22
        halo.name = "halo"
        spin.addChild(halo)

        let body = SKShapeNode(circleOfRadius: radius)
        body.fillColor = teamColor
        body.strokeColor = SKColor.white.withAlphaComponent(0.75)
        body.lineWidth = 2
        body.glowWidth = 12
        body.name = "body"
        spin.addChild(body)

        // Liquid glass shell
        let glass = SKShapeNode(circleOfRadius: radius * 0.94)
        glass.fillColor = SKColor.white.withAlphaComponent(0.1)
        glass.strokeColor = SKColor.white.withAlphaComponent(0.28)
        glass.lineWidth = 1.2
        glass.name = "glass"
        spin.addChild(glass)

        let rings = max(1, (patternId % 3) + 1)
        for i in 0..<rings {
            let rr = radius * (0.4 + CGFloat(i) * 0.15)
            let ring = SKShapeNode(circleOfRadius: rr)
            ring.strokeColor = SKColor.white.withAlphaComponent(0.14)
            ring.lineWidth = 1
            ring.fillColor = .clear
            spin.addChild(ring)
        }

        // Speculars on body (roll with sphere)
        let spec = SKShapeNode(ellipseOf: CGSize(width: radius * 0.58, height: radius * 0.3))
        spec.fillColor = SKColor.white.withAlphaComponent(0.48)
        spec.strokeColor = .clear
        spec.position = CGPoint(x: -radius * 0.3, y: radius * 0.4)
        spin.addChild(spec)

        // Face billboard — does NOT inherit spin
        let face = makeFace(radius: radius, faceId: faceId, angry: angry, style: emoteStyle)
        face.name = "faceBillboard"
        face.zPosition = 5
        root.addChild(face)

        return root
    }

    static func makeFace(radius: CGFloat, faceId: Int, angry: Bool, style: String) -> SKNode {
        let face = SKNode()

        let visorH = radius * 0.5
        let visor = SKShapeNode(rectOf: CGSize(width: radius * 1.22, height: visorH), cornerRadius: radius * 0.2)
        visor.fillColor = SKColor(white: 0.03, alpha: 0.94)
        visor.strokeColor = SKColor.white.withAlphaComponent(0.12)
        visor.position = CGPoint(x: 0, y: radius * 0.08)
        visor.name = "visor"
        face.addChild(visor)

        let eyeY = radius * 0.12
        let spread: CGFloat = 7.5 + CGFloat(faceId % 3) * 0.5
        for (i, sx) in [-spread, spread].enumerated() {
            let eye = SKShapeNode(rectOf: CGSize(width: 7.5, height: angry ? 3.2 : 4.5), cornerRadius: 1)
            eye.fillColor = SKColor(red: 0.3, green: 0.95, blue: 1.0, alpha: 1)
            eye.glowWidth = 6
            eye.position = CGPoint(x: sx, y: eyeY)
            eye.name = i == 0 ? "eyeL" : "eyeR"
            face.addChild(eye)
        }

        let mouth = SKShapeNode(rectOf: CGSize(width: angry ? 11 : 7, height: 2), cornerRadius: 1)
        mouth.fillColor = SKColor.white.withAlphaComponent(0.9)
        mouth.position = CGPoint(x: 0, y: -radius * 0.06)
        mouth.name = "mouth"
        face.addChild(mouth)

        // Tongue (hidden unless emote)
        let tongue = SKShapeNode(ellipseOf: CGSize(width: 8, height: 10))
        tongue.fillColor = SKColor(red: 1, green: 0.35, blue: 0.45, alpha: 1)
        tongue.position = CGPoint(x: 0, y: -radius * 0.18)
        tongue.name = "tongue"
        tongue.isHidden = style != "tongue"
        face.addChild(tongue)

        applyIdleEmote(face, style: style)
        return face
    }

    /// Idle blink / wink loop
    static func applyIdleEmote(_ face: SKNode, style: String) {
        face.removeAction(forKey: "emoteIdle")
        guard let eyeL = face.childNode(withName: "eyeL"), let eyeR = face.childNode(withName: "eyeR") else { return }

        switch style {
        case "blink", "neutral":
            let blink = SKAction.sequence([
                .wait(forDuration: Double.random(in: 2.2...4.0)),
                .run {
                    eyeL.yScale = 0.15; eyeR.yScale = 0.15
                },
                .wait(forDuration: 0.09),
                .run {
                    eyeL.yScale = 1; eyeR.yScale = 1
                }
            ])
            face.run(.repeatForever(blink), withKey: "emoteIdle")
        case "wink":
            let wink = SKAction.sequence([
                .wait(forDuration: 2.5),
                .run { eyeR.yScale = 0.12 },
                .wait(forDuration: 0.2),
                .run { eyeR.yScale = 1 }
            ])
            face.run(.repeatForever(wink), withKey: "emoteIdle")
        default:
            break
        }
    }

    /// Event mimik: eliminate → tongue, hit → grin, etc.
    static func playEventEmote(_ ballRoot: SKNode, event: String, equippedStyle: String) {
        guard let face = ballRoot.childNode(withName: "faceBillboard") else { return }
        let tongue = face.childNode(withName: "tongue")
        let mouth = face.childNode(withName: "mouth") as? SKShapeNode

        switch event {
        case "eliminate":
            if equippedStyle == "tongue" || equippedStyle == "grin" {
                tongue?.isHidden = false
                tongue?.run(.sequence([
                    .scale(to: 1.2, duration: 0.12),
                    .wait(forDuration: 0.7),
                    .run { tongue?.isHidden = equippedStyle != "tongue" }
                ]))
            }
            mouth?.run(.sequence([.scaleX(to: 1.4, duration: 0.1), .scaleX(to: 1.0, duration: 0.3)]))
        case "hit":
            mouth?.run(.sequence([.scaleX(to: 1.5, duration: 0.08), .scaleX(to: 1.0, duration: 0.2)]))
        case "fall":
            face.childNode(withName: "eyeL")?.yScale = 1.4
            face.childNode(withName: "eyeR")?.yScale = 1.4
            face.run(.sequence([.wait(forDuration: 0.5), .run {
                face.childNode(withName: "eyeL")?.yScale = 1
                face.childNode(withName: "eyeR")?.yScale = 1
            }]))
        default:
            break
        }
    }

    /// Roll spinBody by distance traveled (circumference).
    static func applyRoll(_ ballRoot: SKNode, dx: CGFloat, dy: CGFloat, radius: CGFloat) {
        guard let spin = ballRoot.childNode(withName: "spinBody") else { return }
        let dist = hypot(dx, dy)
        guard dist > 0.01 else { return }
        let angle = dist / max(radius, 1)
        // roll around axis perpendicular to movement in 2D plane
        spin.zRotation -= angle * (dx >= 0 ? 1 : -1)
    }

    static func pulseHalo(_ node: SKNode) {
        guard let spin = node.childNode(withName: "spinBody"),
              let halo = spin.childNode(withName: "halo") else { return }
        halo.run(.repeatForever(.sequence([
            .group([.scale(to: 1.1, duration: 1.0), .fadeAlpha(to: 0.55, duration: 1.0)]),
            .group([.scale(to: 1.0, duration: 1.0), .fadeAlpha(to: 1.0, duration: 1.0)])
        ])))
    }

    static func idleBob(_ node: SKNode) {
        node.run(.repeatForever(.sequence([
            .moveBy(x: 0, y: 2.5, duration: 1.1),
            .moveBy(x: 0, y: -2.5, duration: 1.1)
        ])), withKey: "bob")
    }

    static func makeGlove(mirrored: Bool, scale: CGFloat = 1) -> SKNode {
        let n = SKNode()
        n.setScale(scale)
        let fist = SKShapeNode(circleOfRadius: 12)
        fist.fillColor = SKColor(red: 0.15, green: 0.55, blue: 1.0, alpha: 1)
        fist.strokeColor = SKColor.white.withAlphaComponent(0.9)
        fist.lineWidth = 1.8
        fist.glowWidth = 12
        n.addChild(fist)
        let spec = SKShapeNode(ellipseOf: CGSize(width: 10, height: 5))
        spec.fillColor = SKColor.white.withAlphaComponent(0.45)
        spec.strokeColor = .clear
        spec.position = CGPoint(x: mirrored ? 2 : -2, y: 4)
        n.addChild(spec)
        return n
    }

    static func makeCrown() -> SKNode {
        let n = SKNode()
        n.name = "crown"
        let base = SKShapeNode(rectOf: CGSize(width: 30, height: 9), cornerRadius: 2)
        base.fillColor = SKColor(red: 1.0, green: 0.78, blue: 0.12, alpha: 1)
        base.strokeColor = .orange
        base.glowWidth = 8
        n.addChild(base)
        for i in -1...1 {
            let peak = SKShapeNode(circleOfRadius: i == 0 ? 4 : 3.2)
            peak.fillColor = SKColor(red: 1.0, green: 0.88, blue: 0.25, alpha: 1)
            peak.position = CGPoint(x: CGFloat(i) * 10, y: 11 + (i == 0 ? 2 : 0))
            peak.glowWidth = 5
            n.addChild(peak)
        }
        return n
    }
}
