import SpriteKit

/// Neon chrome ball closer to title art: glass shell, specular, gloves, crown.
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

        // Soft contact shadow
        let shadow = SKShapeNode(ellipseOf: CGSize(width: radius * 1.7, height: radius * 0.38))
        shadow.fillColor = SKColor.black.withAlphaComponent(0.45)
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: 0, y: -radius * 1.08)
        shadow.zPosition = -3
        shadow.name = "shadow"
        root.addChild(shadow)

        let spin = SKNode()
        spin.name = "spinBody"
        root.addChild(spin)

        // Outer neon bloom (title-art glow)
        let bloom = SKShapeNode(circleOfRadius: radius * 1.48)
        bloom.fillColor = teamColor.withAlphaComponent(0.07)
        bloom.strokeColor = teamColor.withAlphaComponent(0.35)
        bloom.lineWidth = 1
        bloom.glowWidth = 36
        bloom.name = "bloom"
        spin.addChild(bloom)

        let halo = SKShapeNode(circleOfRadius: radius * 1.28)
        halo.fillColor = teamColor.withAlphaComponent(0.12)
        halo.strokeColor = teamColor.withAlphaComponent(0.7)
        halo.lineWidth = 2.8
        halo.glowWidth = 20
        halo.name = "halo"
        spin.addChild(halo)

        // Core body — solid team color (single color rule)
        let body = SKShapeNode(circleOfRadius: radius)
        body.fillColor = teamColor
        body.strokeColor = SKColor.white.withAlphaComponent(0.55)
        body.lineWidth = 1.5
        body.glowWidth = 8
        body.name = "body"
        spin.addChild(body)

        // Chrome / glass multilayer (refraction simulation)
        let glassOuter = SKShapeNode(circleOfRadius: radius * 0.97)
        glassOuter.fillColor = SKColor.white.withAlphaComponent(0.06)
        glassOuter.strokeColor = SKColor.white.withAlphaComponent(0.35)
        glassOuter.lineWidth = 1.4
        glassOuter.name = "glassOuter"
        spin.addChild(glassOuter)

        // Chromatic rim (light dispersion)
        let chroma = SKShapeNode(circleOfRadius: radius * 0.99)
        chroma.fillColor = .clear
        chroma.strokeColor = SKColor.cyan.withAlphaComponent(0.25)
        chroma.lineWidth = 1.0
        chroma.glowWidth = 4
        spin.addChild(chroma)

        let glassInner = SKShapeNode(circleOfRadius: radius * 0.78)
        glassInner.fillColor = SKColor.white.withAlphaComponent(0.05)
        glassInner.strokeColor = SKColor.white.withAlphaComponent(0.12)
        glassInner.lineWidth = 0.8
        spin.addChild(glassInner)

        // Pattern rings
        let rings = max(1, (patternId % 3) + 1)
        for i in 0..<rings {
            let rr = radius * (0.38 + CGFloat(i) * 0.14)
            let ring = SKShapeNode(circleOfRadius: rr)
            ring.strokeColor = SKColor.white.withAlphaComponent(0.12)
            ring.lineWidth = 1
            ring.fillColor = .clear
            spin.addChild(ring)
        }

        // Primary specular (Fresnel-like highlight)
        let specMain = SKShapeNode(ellipseOf: CGSize(width: radius * 0.62, height: radius * 0.28))
        specMain.fillColor = SKColor.white.withAlphaComponent(0.55)
        specMain.strokeColor = .clear
        specMain.position = CGPoint(x: -radius * 0.32, y: radius * 0.42)
        specMain.zRotation = -0.35
        spin.addChild(specMain)

        // Secondary smaller highlight
        let spec2 = SKShapeNode(ellipseOf: CGSize(width: radius * 0.22, height: radius * 0.12))
        spec2.fillColor = SKColor.white.withAlphaComponent(0.7)
        spec2.strokeColor = .clear
        spec2.position = CGPoint(x: -radius * 0.18, y: radius * 0.55)
        spin.addChild(spec2)

        // Bottom light bounce
        let bounce = SKShapeNode(ellipseOf: CGSize(width: radius * 0.7, height: radius * 0.2))
        bounce.fillColor = teamColor.withAlphaComponent(0.25)
        bounce.strokeColor = .clear
        bounce.position = CGPoint(x: 0, y: -radius * 0.55)
        spin.addChild(bounce)

        let face = makeFace(radius: radius, faceId: faceId, angry: angry, style: emoteStyle)
        face.name = "faceBillboard"
        face.zPosition = 5
        root.addChild(face)

        return root
    }

    static func makeFace(radius: CGFloat, faceId: Int, angry: Bool, style: String) -> SKNode {
        let face = SKNode()

        // Dark visor band like title art
        let visor = SKShapeNode(rectOf: CGSize(width: radius * 1.28, height: radius * 0.48), cornerRadius: radius * 0.18)
        visor.fillColor = SKColor(white: 0.02, alpha: 0.92)
        visor.strokeColor = SKColor.white.withAlphaComponent(0.15)
        visor.lineWidth = 1
        visor.position = CGPoint(x: 0, y: radius * 0.06)
        visor.name = "visor"
        face.addChild(visor)

        // Visor glass shine
        let visorSpec = SKShapeNode(rectOf: CGSize(width: radius * 1.1, height: radius * 0.12), cornerRadius: 2)
        visorSpec.fillColor = SKColor.white.withAlphaComponent(0.12)
        visorSpec.strokeColor = .clear
        visorSpec.position = CGPoint(x: 0, y: radius * 0.18)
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
        let angle = dist / max(radius, 1)
        spin.zRotation -= angle * (dx >= 0 ? 1 : -1)
    }

    static func pulseHalo(_ node: SKNode) {
        guard let spin = node.childNode(withName: "spinBody") else { return }
        if let halo = spin.childNode(withName: "halo") {
            halo.run(.repeatForever(.sequence([
                .group([.scale(to: 1.12, duration: 1.1), .fadeAlpha(to: 0.5, duration: 1.1)]),
                .group([.scale(to: 1.0, duration: 1.1), .fadeAlpha(to: 1.0, duration: 1.1)])
            ])))
        }
        if let bloom = spin.childNode(withName: "bloom") {
            bloom.run(.repeatForever(.sequence([
                .fadeAlpha(to: 0.5, duration: 1.4),
                .fadeAlpha(to: 1.0, duration: 1.4)
            ])))
        }
    }

    static func idleBob(_ node: SKNode) {
        node.run(.repeatForever(.sequence([
            .moveBy(x: 0, y: 2.5, duration: 1.1),
            .moveBy(x: 0, y: -2.5, duration: 1.1)
        ])), withKey: "bob")
    }

    /// Boxing gloves — bright neon blue like title art
    static func makeGlove(mirrored: Bool, scale: CGFloat = 1) -> SKNode {
        let n = SKNode()
        n.setScale(scale)
        let fist = SKShapeNode(circleOfRadius: 13)
        fist.fillColor = SKColor(red: 0.12, green: 0.55, blue: 1.0, alpha: 1)
        fist.strokeColor = SKColor.white.withAlphaComponent(0.95)
        fist.lineWidth = 2
        fist.glowWidth = 16
        n.addChild(fist)
        let shell = SKShapeNode(circleOfRadius: 11)
        shell.fillColor = SKColor.white.withAlphaComponent(0.12)
        shell.strokeColor = SKColor.cyan.withAlphaComponent(0.5)
        shell.lineWidth = 1
        n.addChild(shell)
        let spec = SKShapeNode(ellipseOf: CGSize(width: 11, height: 5))
        spec.fillColor = SKColor.white.withAlphaComponent(0.55)
        spec.strokeColor = .clear
        spec.position = CGPoint(x: mirrored ? 2 : -2, y: 5)
        n.addChild(spec)
        return n
    }

    /// Golden crown matching title art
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
            peak.strokeColor = SKColor.orange.withAlphaComponent(0.8)
            peak.position = CGPoint(x: CGFloat(i) * 11, y: 12 + (i == 0 ? 3 : 0))
            peak.glowWidth = 7
            n.addChild(peak)
        }
        // Jewel
        let gem = SKShapeNode(circleOfRadius: 2.5)
        gem.fillColor = SKColor.cyan
        gem.glowWidth = 6
        gem.position = CGPoint(x: 0, y: 2)
        n.addChild(gem)
        return n
    }
}
