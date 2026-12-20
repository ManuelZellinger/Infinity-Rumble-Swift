import SpriteKit

/// Eine Teamfarbe pro Kugel (wie gefordert) — Look nah am Titelbild:
/// chrome sphere, visor face, specular glass, optional gloves + crown.
enum NeonBallFactory {

    static func make(
        radius: CGFloat,
        teamColor: SKColor,
        patternId: Int = 0,
        faceId: Int = 0,
        angry: Bool = true
    ) -> SKNode {
        let root = SKNode()
        root.name = "neonBall"

        // Soft ground contact shadow (depth)
        let shadow = SKShapeNode(ellipseOf: CGSize(width: radius * 1.55, height: radius * 0.42))
        shadow.fillColor = SKColor.black.withAlphaComponent(0.4)
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: 0, y: -radius * 1.05)
        shadow.zPosition = -2
        shadow.name = "shadow"
        root.addChild(shadow)

        // Outer neon halo — same hue as team only
        let halo = SKShapeNode(circleOfRadius: radius * 1.38)
        halo.fillColor = teamColor.withAlphaComponent(0.1)
        halo.strokeColor = teamColor.withAlphaComponent(0.55)
        halo.lineWidth = 2.5
        halo.glowWidth = 22
        halo.name = "halo"
        root.addChild(halo)

        // Core sphere — single solid team color
        let body = SKShapeNode(circleOfRadius: radius)
        body.fillColor = teamColor
        body.strokeColor = SKColor.white.withAlphaComponent(0.75)
        body.lineWidth = 2
        body.glowWidth = 12
        body.name = "body"
        root.addChild(body)

        // Liquid-glass shell (transparent overlay, no second color)
        let glass = SKShapeNode(circleOfRadius: radius * 0.94)
        glass.fillColor = SKColor.white.withAlphaComponent(0.1)
        glass.strokeColor = SKColor.white.withAlphaComponent(0.28)
        glass.lineWidth = 1.2
        glass.name = "glass"
        root.addChild(glass)

        // Subtle pattern rings in white only (not a second team color)
        let rings = max(1, (patternId % 3) + 1)
        for i in 0..<rings {
            let rr = radius * (0.4 + CGFloat(i) * 0.15)
            let ring = SKShapeNode(circleOfRadius: rr)
            ring.strokeColor = SKColor.white.withAlphaComponent(0.14)
            ring.lineWidth = 1
            ring.fillColor = .clear
            root.addChild(ring)
        }

        // Dark visor (logo face)
        let visorH = radius * 0.5
        let visor = SKShapeNode(rectOf: CGSize(width: radius * 1.22, height: visorH), cornerRadius: radius * 0.2)
        visor.fillColor = SKColor(white: 0.03, alpha: 0.94)
        visor.strokeColor = SKColor.white.withAlphaComponent(0.12)
        visor.position = CGPoint(x: 0, y: radius * 0.08)
        root.addChild(visor)

        // Angry cyan eyes (white/cyan light only — not team recolor)
        let eyeY = radius * 0.12
        let spread: CGFloat = 7.5 + CGFloat(faceId % 3) * 0.5
        for sx in [-spread, spread] {
            let eye = SKShapeNode(rectOf: CGSize(width: 7.5, height: angry ? 3.2 : 4.5), cornerRadius: 1)
            eye.fillColor = SKColor(red: 0.3, green: 0.95, blue: 1.0, alpha: 1)
            eye.glowWidth = 6
            eye.position = CGPoint(x: sx, y: eyeY)
            root.addChild(eye)
        }

        // Mouth line
        let mouth = SKShapeNode(rectOf: CGSize(width: angry ? 11 : 7, height: 2), cornerRadius: 1)
        mouth.fillColor = SKColor.white.withAlphaComponent(0.9)
        mouth.position = CGPoint(x: 0, y: -radius * 0.06)
        root.addChild(mouth)

        // Primary specular (glass highlight)
        let spec = SKShapeNode(ellipseOf: CGSize(width: radius * 0.58, height: radius * 0.3))
        spec.fillColor = SKColor.white.withAlphaComponent(0.48)
        spec.strokeColor = .clear
        spec.position = CGPoint(x: -radius * 0.3, y: radius * 0.4)
        root.addChild(spec)

        // Secondary small glint
        let glint = SKShapeNode(ellipseOf: CGSize(width: radius * 0.2, height: radius * 0.1))
        glint.fillColor = SKColor.white.withAlphaComponent(0.3)
        glint.strokeColor = .clear
        glint.position = CGPoint(x: radius * 0.22, y: radius * 0.18)
        root.addChild(glint)

        return root
    }

    /// Chrome boxing gloves like title art — blue/cyan metallic, not team-colored.
    static func makeGlove(mirrored: Bool, scale: CGFloat = 1) -> SKNode {
        let n = SKNode()
        n.setScale(scale)

        let fist = SKShapeNode(circleOfRadius: 12)
        fist.fillColor = SKColor(red: 0.15, green: 0.55, blue: 1.0, alpha: 1)
        fist.strokeColor = SKColor.white.withAlphaComponent(0.9)
        fist.lineWidth = 1.8
        fist.glowWidth = 12
        n.addChild(fist)

        // Glass specular on glove
        let spec = SKShapeNode(ellipseOf: CGSize(width: 10, height: 5))
        spec.fillColor = SKColor.white.withAlphaComponent(0.45)
        spec.strokeColor = .clear
        spec.position = CGPoint(x: mirrored ? 2 : -2, y: 4)
        n.addChild(spec)

        // Wrist band
        let band = SKShapeNode(rectOf: CGSize(width: 10, height: 5), cornerRadius: 2)
        band.fillColor = SKColor(red: 0.1, green: 0.35, blue: 0.85, alpha: 1)
        band.strokeColor = SKColor.white.withAlphaComponent(0.4)
        band.position = CGPoint(x: mirrored ? -8 : 8, y: -2)
        n.addChild(band)

        return n
    }

    /// Gold crown like title art
    static func makeCrown() -> SKNode {
        let n = SKNode()
        n.name = "crown"

        let base = SKShapeNode(rectOf: CGSize(width: 30, height: 9), cornerRadius: 2)
        base.fillColor = SKColor(red: 1.0, green: 0.78, blue: 0.12, alpha: 1)
        base.strokeColor = SKColor(red: 1.0, green: 0.55, blue: 0.05, alpha: 1)
        base.lineWidth = 1
        base.glowWidth = 8
        n.addChild(base)

        for i in -1...1 {
            let peak = SKShapeNode(circleOfRadius: i == 0 ? 4 : 3.2)
            peak.fillColor = SKColor(red: 1.0, green: 0.88, blue: 0.25, alpha: 1)
            peak.strokeColor = SKColor.orange.withAlphaComponent(0.6)
            peak.glowWidth = 5
            peak.position = CGPoint(x: CGFloat(i) * 10, y: 11 + (i == 0 ? 2 : 0))
            n.addChild(peak)
        }

        // Jewel
        let jewel = SKShapeNode(circleOfRadius: 2.5)
        jewel.fillColor = SKColor.cyan
        jewel.glowWidth = 6
        jewel.position = CGPoint(x: 0, y: 2)
        n.addChild(jewel)

        return n
    }

    static func pulseHalo(_ node: SKNode) {
        guard let halo = node.childNode(withName: "halo") else { return }
        halo.run(.repeatForever(.sequence([
            .group([.scale(to: 1.1, duration: 1.0), .fadeAlpha(to: 0.55, duration: 1.0)]),
            .group([.scale(to: 1.0, duration: 1.0), .fadeAlpha(to: 1.0, duration: 1.0)])
        ])))
    }

    /// Idle float / breathe for fluid feel
    static func idleBob(_ node: SKNode) {
        node.run(.repeatForever(.sequence([
            .moveBy(x: 0, y: 3, duration: 1.1),
            .moveBy(x: 0, y: -3, duration: 1.1)
        ])), withKey: "bob")
    }
}
