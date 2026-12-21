import SpriteKit

enum FluidGlassFX {
    /// Liquid ripple + chromatic rings + specular flash
    static func ripple(at p: CGPoint, color: SKColor, in scene: SKScene) {
        let hues: [SKColor] = [color, .cyan, .white]
        for i in 0..<3 {
            let r = SKShapeNode(circleOfRadius: 7 + CGFloat(i) * 5)
            r.strokeColor = hues[i].withAlphaComponent(0.75 - CGFloat(i) * 0.15)
            r.lineWidth = 2.4 - CGFloat(i) * 0.5
            r.glowWidth = 12
            r.fillColor = .clear
            r.position = p
            r.zPosition = 40
            scene.addChild(r)
            r.run(.sequence([
                .group([
                    .scale(to: 3.4 + CGFloat(i) * 0.45, duration: 0.45),
                    .fadeOut(withDuration: 0.45)
                ]),
                .removeFromParent()
            ]))
        }
        let flash = SKShapeNode(circleOfRadius: 5)
        flash.fillColor = SKColor.white.withAlphaComponent(0.65)
        flash.strokeColor = .clear
        flash.glowWidth = 16
        flash.position = p
        scene.addChild(flash)
        flash.run(.sequence([.group([.scale(to: 1.8, duration: 0.16), .fadeOut(withDuration: 0.16)]), .removeFromParent()]))
    }

    static func impactShake(_ node: SKNode, amount: CGFloat) {
        node.run(.sequence([
            .moveBy(x: amount, y: 0, duration: 0.03),
            .moveBy(x: -amount * 2, y: 0, duration: 0.04),
            .moveBy(x: amount, y: 0, duration: 0.03)
        ]))
    }

    static func ambientBlobs(in parent: SKNode, size: CGSize) {
        let layer = SKNode()
        layer.zPosition = -20
        layer.name = "liquidAmbient"
        parent.addChild(layer)
        let colors: [SKColor] = [
            SKColor.cyan.withAlphaComponent(0.11),
            SKColor.purple.withAlphaComponent(0.1),
            SKColor.magenta.withAlphaComponent(0.07),
            SKColor.blue.withAlphaComponent(0.08)
        ]
        for i in 0..<7 {
            let r = CGFloat.random(in: 36...95)
            let b = SKShapeNode(circleOfRadius: r)
            b.fillColor = colors[i % colors.count]
            b.strokeColor = .clear
            b.glowWidth = 34
            b.position = CGPoint(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height)
            )
            layer.addChild(b)
            let dx = CGFloat.random(in: -55...55)
            let dy = CGFloat.random(in: -45...45)
            b.run(.repeatForever(.sequence([
                .group([.moveBy(x: dx, y: dy, duration: 5.0), .scale(to: 1.18, duration: 5.0)]),
                .group([.moveBy(x: -dx, y: -dy, duration: 5.0), .scale(to: 1.0, duration: 5.0)])
            ])))
        }
    }
}
