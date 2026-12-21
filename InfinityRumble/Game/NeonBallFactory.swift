import SpriteKit

/// Liquid glass sphere: multi-zone transparent tints, refraction layers, neon rim.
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

        let shadow = SKShapeNode(ellipseOf: CGSize(width: radius * 1.75, height: radius * 0.36))
        shadow.fillColor = SKColor.black.withAlphaComponent(0.42)
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: 0, y: -radius * 1.1)
        shadow.zPosition = -4
        shadow.name = "shadow"
        root.addChild(shadow)

        let spin = SKNode()
        spin.name = "spinBody"
        root.addChild(spin)

        // Soft outer liquid bloom
        let bloom = SKShapeNode(circleOfRadius: radius * 1.5)
        bloom.fillColor = teamColor.withAlphaComponent(0.06)
        bloom.strokeColor = teamColor.withAlphaComponent(0.28)
        bloom.lineWidth = 1
        bloom.glowWidth = 40
        bloom.name = "bloom"
        spin.addChild(bloom)

        // Main glass body — mostly transparent with team tint
        let body = SKShapeNode(circleOfRadius: radius)
        body.fillColor = teamColor.withAlphaComponent(0.55)
        body.strokeColor = SKColor.white.withAlphaComponent(0.5)
        body.lineWidth = 1.6
        body.glowWidth = 10
        body.name = "body"
        spin.addChild(body)

        // Liquid zones: different transparent tints around the sphere
        let zones: [(CGPoint, CGFloat, SKColor)] = [
            (CGPoint(x: -radius * 0.35, y: radius * 0.25), radius * 0.55, teamColor.withAlphaComponent(0.28)),
            (CGPoint(x: radius * 0.4, y: -radius * 0.15), radius * 0.48, SKColor.cyan.withAlphaComponent(0.18)),
            (CGPoint(x: 0, y: -radius * 0.4), radius * 0.42, teamColor.withAlphaComponent(0.22)),
            (CGPoint(x: radius * 0.15, y: radius * 0.45), radius * 0.35, SKColor.white.withAlphaComponent(0.12)),
            (CGPoint(x: -radius * 0.2, y: -radius * 0.05), radius * 0.4, SKColor.purple.withAlphaComponent(0.12))
        ]
        for (pos, r, col) in zones {
            let z = SKShapeNode(circleOfRadius: r)
            z.fillColor = col
            z.strokeColor = .clear
            z.position = pos
            z.alpha = 0.9
            spin.addChild(z)
        }

        // Glass shell (refraction edge)
        let shell = SKShapeNode(circleOfRadius: radius * 0.98)
        shell.fillColor = SKColor.white.withAlphaComponent(0.07)
        shell.strokeColor = SKColor.white.withAlphaComponent(0.4)
        shell.lineWidth = 1.5
        shell.name = "glassShell"
        spin.addChild(shell)

        // Chromatic rim
        let chroma = SKShapeNode(circleOfRadius: radius * 1.02)
        chroma.fillColor = .clear
        chroma.strokeColor = SKColor.cyan.withAlphaComponent(0.3)
        chroma.lineWidth = 1.1
        chroma.glowWidth = 5
        spin.addChild(chroma)

        // Inner liquid lens
        let lens = SKShapeNode(circleOfRadius: radius * 0.72)
        lens.fillColor = SKColor.white.withAlphaComponent(0.06)
        lens.strokeColor = SKColor.white.withAlphaComponent(0.1)
        lens.lineWidth = 0.8
        spin.addChild(lens)

        // Pattern rings (subtle)
        let rings = max(1, (patternId % 3) + 1)
        for i in 0..<rings {
            let rr = radius * (0.4 + CGFloat(i) * 0.13)
            let ring = SKShapeNode(circleOfRadius: rr)
            ring.strokeColor = SKColor.white.withAlphaComponent(0.1)
            ring.lineWidth = 1
            ring.fillColor = .clear
            spin.addChild(ring)
        }

        // Specular highlights (wet glass)
        let spec1 = SKShapeNode(ellipseOf: CGSize(width: radius * 0.55, height: radius * 0.22))
        spec1.fillColor = SKColor.white.withAlphaComponent(0.55)
        spec1.strokeColor = .clear
        spec1.position = CGPoint(x: -radius * 0.3, y: radius * 0.45)
        spec1.zRotation = -0.4
        spin.addChild(spec1)

        let spec2 = SKShapeNode(ellipseOf: CGSize(width: radius * 0.18, height: radius * 0.1))
        spec2.fillColor = SKColor.white.withAlphaComponent(0.75)
        spec2.strokeColor = .clear
        spec2.position = CGPoint(x: -radius * 0.15, y: radius * 0.58)
        spin.addChild(spec2)

        // Bottom caustic
        let caustic = SKShapeNode(ellipseOf: CGSize(width: radius * 0.65, height: radius * 0.18))
        caustic.fillColor = teamColor.withAlphaComponent(0.2)
        caustic.strokeColor = .clear
        caustic.position = CGPoint(x: radius * 0.05, y: -radius * 0.55)
        spin.addChild(caustic)

        let face = makeFace(radius: radius, faceId: faceId, angry: angry, style: emoteStyle)
        face.name = "faceBillboard"
        face.zPosition = 6
        root.addChild(face)

        return root
    }

    static func makeFace(radius: CGFloat, faceId: Int, angry: Bool, style: String) -> SKNode {
        let face = SKNode()
        let visor = SKShapeNode(rectOf: CGSize(width: radius * 1.26, height: radius * 0.46), cornerRadius: radius * 0.16)
        visor.fillColor = SKColor(white: 0.02, alpha: 0.88)
        visor.strokeColor = SKColor.white.withAlphaComponent(0.18)
        visor.lineWidth = 1
        visor.position = CGPoint(x: 0, y: radius * 0.05)
        visor.name = "visor"
        face.addChild(visor)

        let visorSpec = SKShapeNode(rectOf: CGSize(width: radius * 1.05, height: radius * 0.1), cornerRadius: 2)
        visorSpec.fillColor = SKColor.white.withAlphaComponent(0.14)
        visorSpec.strokeColor = .clear
        visorSpec.position = CGPoint(x: 0, y: radius * 0.16)
        face.addChild(visorSpec)

        let eyeY = radius * 0.1
        let spread: CGFloat = 7.5 + CGFloat(faceId % 3) * 0.5
        for (i, sx) in [-spread, spread].enumerated() {
            let eye = SKShapeNode(rectOf: CGSize(width: 7.8, height: angry ? 3.0 : 4.4), cornerRadius: 1)
            eye.fillColor = SKColor(red: 0.25, green: 0.95, blue: 1.0, alpha: 1)
            eye.glowWidth = 8
            eye.position = CGPoint(x: sx, y: eyeY)
            eye.name = i == 0 ? "eyeL" : "eyeR"
            face.addChild(eye)
        }

        let mouth = SKShapeNode(rectOf: CGSize(width: angry ? 12 : 7, height: 2.2), cornerRadius: 1)
        mouth.fillColor = SKColor.white.withAlphaComponent(0.92)
        mouth.position = CGPoint(x: 0, y: -radius * 0.08)
        mouth.name = "mouth"
        face.addChild(mouth)

        let tongue = SKShapeNode(ellipseOf: CGSize(width: 8, height: 10))
        tongue.fillColor = SKColor(red: 1, green: 0.35, blue: 0.45, alpha: 1)
        tongue.position = CGPoint(x: 0, y: -radius * 0.2)
        tongue.name = "tongue"
        tongue.isHidden = style != "tongue"
        face.addChild(tongue)

        applyIdleEmote(face, style: style)
        return face
    }

    static func applyIdleEmote(_ face: SKNode, style: String) {
        face.removeAction(forKey: "emoteIdle")
        guard let eyeL = face.childNode(withName: "eyeL"), let eyeR = face.childNode(withName: "eyeR") else { return }
        switch style {
        case "blink", "neutral":
            face.run(.repeatForever(.sequence([
                .wait(forDuration: Double.random(in: 2.2...4.0)),
                .run { eyeL.yScale = 0.15; eyeR.yScale = 0.15 },
                .wait(forDuration: 0.09),
                .run { eyeL.yScale = 1; eyeR.yScale = 1 }
            ])), withKey: "emoteIdle")
        case "wink":
            face.run(.repeatForever(.sequence([
                .wait(forDuration: 2.5),
                .run { eyeR.yScale = 0.12 },
                .wait(forDuration: 0.2),
                .run { eyeR.yScale = 1 }
            ])), withKey: "emoteIdle")
        default: break
        }
    }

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
        default: break
        }
    }

    static func applyRoll(_ ballRoot: SKNode, dx: CGFloat, dy: CGFloat, radius: CGFloat) {
        guard let spin = ballRoot.childNode(withName: "spinBody") else { return }
        let dist = hypot(dx, dy)
        guard dist > 0.01 else { return }
        spin.zRotation -= (dist / max(radius, 1)) * (dx >= 0 ? 1 : -1)
    }

    static func pulseHalo(_ node: SKNode) {
        guard let spin = node.childNode(withName: "spinBody") else { return }
        if let bloom = spin.childNode(withName: "bloom") {
            bloom.run(.repeatForever(.sequence([
                .fadeAlpha(to: 0.45, duration: 1.3),
                .fadeAlpha(to: 1.0, duration: 1.3)
            ])))
        }
    }

    static func idleBob(_ node: SKNode) {
        node.run(.repeatForever(.sequence([
            .moveBy(x: 0, y: 2.2, duration: 1.15),
            .moveBy(x: 0, y: -2.2, duration: 1.15)
        ])), withKey: "bob")
    }

    static func makeGlove(mirrored: Bool, scale: CGFloat = 1) -> SKNode {
        let n = SKNode()
        n.setScale(scale)
        let fist = SKShapeNode(circleOfRadius: 13)
        fist.fillColor = SKColor(red: 0.12, green: 0.55, blue: 1.0, alpha: 0.92)
        fist.strokeColor = SKColor.white.withAlphaComponent(0.95)
        fist.lineWidth = 2
        fist.glowWidth = 16
        n.addChild(fist)
        let shell = SKShapeNode(circleOfRadius: 11)
        shell.fillColor = SKColor.white.withAlphaComponent(0.15)
        shell.strokeColor = SKColor.cyan.withAlphaComponent(0.45)
        shell.lineWidth = 1
        n.addChild(shell)
        let spec = SKShapeNode(ellipseOf: CGSize(width: 11, height: 5))
        spec.fillColor = SKColor.white.withAlphaComponent(0.55)
        spec.strokeColor = .clear
        spec.position = CGPoint(x: mirrored ? 2 : -2, y: 5)
        n.addChild(spec)
        return n
    }

    static func makeCrown() -> SKNode {
        let n = SKNode()
        n.name = "crown"
        let base = SKShapeNode(rectOf: CGSize(width: 32, height: 10), cornerRadius: 2)
        base.fillColor = SKColor(red: 1.0, green: 0.82, blue: 0.15, alpha: 1)
        base.strokeColor = SKColor(red: 1.0, green: 0.55, blue: 0.05, alpha: 1)
        base.lineWidth = 1.2
        base.glowWidth = 12
        n.addChild(base)
        for i in -1...1 {
            let peak = SKShapeNode(circleOfRadius: i == 0 ? 4.5 : 3.4)
            peak.fillColor = SKColor(red: 1.0, green: 0.9, blue: 0.3, alpha: 1)
            peak.position = CGPoint(x: CGFloat(i) * 11, y: 12 + (i == 0 ? 3 : 0))
            peak.glowWidth = 7
            n.addChild(peak)
        }
        let gem = SKShapeNode(circleOfRadius: 2.5)
        gem.fillColor = SKColor.cyan
        gem.glowWidth = 6
        gem.position = CGPoint(x: 0, y: 2)
        n.addChild(gem)
        return n
    }
}
