import SpriteKit

/// Neon + faux Liquid Glass ball (Specular, rim, visor face).
/// Real system Liquid Glass is SwiftUI-only; in SpriteKit we approximate.
enum NeonBallFactory {

    static func make(
        radius: CGFloat,
        teamColor: SKColor = SKColor(red: 0.55, green: 0.12, blue: 0.98, alpha: 1),
        patternId: Int = 0,
        faceId: Int = 0
    ) -> SKNode {
        let root = SKNode()

        // Outer glow halo (neon)
        let halo = SKShapeNode(circleOfRadius: radius * 1.35)
        halo.fillColor = teamColor.withAlphaComponent(0.12)
        halo.strokeColor = teamColor.withAlphaComponent(0.45)
        halo.lineWidth = 2
        halo.glowWidth = 18
        root.addChild(halo)

        // Glass body
        let body = SKShapeNode(circleOfRadius: radius)
        body.fillColor = teamColor
        body.strokeColor = SKColor.white.withAlphaComponent(0.85)
        body.lineWidth = 2.2
        body.glowWidth = 14
        body.name = "body"
        root.addChild(body)

        // Inner translucent shell (liquid-glass read)
        let shell = SKShapeNode(circleOfRadius: radius * 0.92)
        shell.fillColor = SKColor.white.withAlphaComponent(0.08)
        shell.strokeColor = SKColor.white.withAlphaComponent(0.25)
        shell.lineWidth = 1
        root.addChild(shell)

        // Chromatic rim (subtle RGB offset feel)
        let rimR = SKShapeNode(circleOfRadius: radius * 1.02)
        rimR.strokeColor = SKColor.red.withAlphaComponent(0.2)
        rimR.lineWidth = 1
        rimR.fillColor = .clear
        root.addChild(rimR)
        let rimC = SKShapeNode(circleOfRadius: radius * 0.98)
        rimC.strokeColor = SKColor.cyan.withAlphaComponent(0.35)
        rimC.lineWidth = 1.2
        rimC.fillColor = .clear
        root.addChild(rimC)

        // Pattern rings
        let rings = max(1, (patternId % 4) + 1)
        for i in 0..<rings {
            let rr = radius * (0.35 + CGFloat(i) * 0.16)
            let ring = SKShapeNode(circleOfRadius: rr)
            ring.strokeColor = SKColor.white.withAlphaComponent(0.18)
            ring.lineWidth = 1
            ring.fillColor = .clear
            root.addChild(ring)
        }

        // Visor face (logo style)
        let visor = SKShapeNode(rectOf: CGSize(width: radius * 1.2, height: radius * 0.52), cornerRadius: radius * 0.18)
        visor.fillColor = SKColor(white: 0.04, alpha: 0.92)
        visor.strokeColor = SKColor.white.withAlphaComponent(0.15)
        visor.position = CGPoint(x: 0, y: radius * 0.06)
        root.addChild(visor)

        let eyeSpread: CGFloat = 7 + CGFloat(faceId % 3)
        for sx in [-eyeSpread, eyeSpread] {
            let eye = SKShapeNode(rectOf: CGSize(width: 7, height: 3.5), cornerRadius: 1)
            eye.fillColor = SKColor.cyan
            eye.glowWidth = 5
            eye.position = CGPoint(x: sx, y: radius * 0.1)
            root.addChild(eye)
        }
        let mouthW: CGFloat = faceId % 2 == 0 ? 10 : 6
        let mouth = SKShapeNode(rectOf: CGSize(width: mouthW, height: 2), cornerRadius: 1)
        mouth.fillColor = SKColor.white.withAlphaComponent(0.9)
        mouth.position = CGPoint(x: 0, y: -radius * 0.05)
        root.addChild(mouth)

        // Specular (glass highlight)
        let spec = SKShapeNode(ellipseOf: CGSize(width: radius * 0.55, height: radius * 0.28))
        spec.fillColor = SKColor.white.withAlphaComponent(0.42)
        spec.strokeColor = .clear
        spec.position = CGPoint(x: -radius * 0.28, y: radius * 0.38)
        root.addChild(spec)

        // Secondary soft highlight
        let spec2 = SKShapeNode(ellipseOf: CGSize(width: radius * 0.22, height: radius * 0.12))
        spec2.fillColor = SKColor.white.withAlphaComponent(0.25)
        spec2.strokeColor = .clear
        spec2.position = CGPoint(x: radius * 0.2, y: radius * 0.15)
        root.addChild(spec2)

        return root
    }

    static func pulseHalo(_ node: SKNode) {
        guard let halo = node.children.first else { return }
        halo.run(.repeatForever(.sequence([
            .group([.scale(to: 1.08, duration: 0.9), .fadeAlpha(to: 0.5, duration: 0.9)]),
            .group([.scale(to: 1.0, duration: 0.9), .fadeAlpha(to: 1.0, duration: 0.9)])
        ])))
    }
}
