import SpriteKit

enum FluidGlassFX {
    /// Soft liquid ripple with chromatic ring
    static func ripple(at p: CGPoint, color: SKColor, in scene: SKScene) {
        for i in 0..<3 {
            let r = SKShapeNode(circleOfRadius: 8 + CGFloat(i) * 4)
            r.strokeColor = (i == 1 ? SKColor.cyan : color).withAlphaComponent(0.7)
            r.lineWidth = 2.2 - CGFloat(i) * 0.4
            r.glowWidth = 10
            r.fillColor = .clear
            r.position = p
            r.zPosition = 40
            scene.addChild(r)
            r.run(.sequence([
                .group([
                    .scale(to: 3.2 + CGFloat(i) * 0.4, duration: 0.42),
                    .fadeOut(withDuration: 0.42)
                ]),
                .removeFromParent()
            ]))
        }
        // Specular flash
        let flash = SKShapeNode(circleOfRadius: 6)
        flash.fillColor = SKColor.white.withAlphaComponent(0.55)
        flash.strokeColor = .clear
        flash.glowWidth = 14
        flash.position = p
        scene.addChild(flash)
        flash.run(.sequence([.fadeOut(withDuration: 0.18), .removeFromParent()]))
    }

    static func impactShake(_ node: SKNode, amount: CGFloat) {
        node.run(.sequence([
            .moveBy(x: amount, y: 0, duration: 0.03),
            .moveBy(x: -amount * 2, y: 0, duration: 0.04),
            .moveBy(x: amount, y: 0, duration: 0.03)
        ]))
    }

    /// Slow liquid blob ambient (background of arena)
    static func ambientBlobs(in parent: SKNode, size: CGSize) {
        let layer = SKNode()
        layer.zPosition = -20
        layer.name = "liquidAmbient"
        parent.addChild(layer)
        let colors: [SKColor] = [
            SKColor.cyan.withAlphaComponent(0.12),
            SKColor.purple.withAlphaComponent(0.1),
            SKColor.magenta.withAlphaComponent(0.08)
        ]
        for i in 0..<6 {
            let r = CGFloat.random(in: 40...90)
            let b = SKShapeNode(circleOfRadius: r)
            b.fillColor = colors[i % colors.count]
            b.strokeColor = .clear
            b.glowWidth = 30
            b.position = CGPoint(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height)
            )
            layer.addChild(b)
            let dx = CGFloat.random(in: -50...50)
            let dy = CGFloat.random(in: -40...40)
            b.run(.repeatForever(.sequence([
                .group([.moveBy(x: dx, y: dy, duration: 4.5), .scale(to: 1.15, duration: 4.5)]),
                .group([.moveBy(x: -dx, y: -dy, duration: 4.5), .scale(to: 1.0, duration: 4.5)])
            ])))
        }
    }
}
