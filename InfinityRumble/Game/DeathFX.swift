import SpriteKit

/// Zerplatzen + bleibender Farbfleck bis Match-Ende.
enum DeathFX {

    /// Particle burst then leave a permanent splat on `splatParent`.
    static func explode(
        at point: CGPoint,
        color: SKColor,
        in scene: SKScene,
        splatParent: SKNode,
        radius: CGFloat = 26
    ) {
        // Shockwave ring
        let ring = SKShapeNode(circleOfRadius: radius * 0.4)
        ring.strokeColor = color
        ring.lineWidth = 4
        ring.fillColor = .clear
        ring.glowWidth = 16
        ring.position = point
        ring.zPosition = 50
        scene.addChild(ring)
        ring.run(.sequence([
            .group([
                .scale(to: 4.5, duration: 0.35),
                .fadeOut(withDuration: 0.35)
            ]),
            .removeFromParent()
        ]))

        // Shatter shards
        for i in 0..<18 {
            let shard = SKShapeNode(circleOfRadius: CGFloat.random(in: 2.5...7))
            let t = CGFloat(i) / 18 * .pi * 2 + CGFloat.random(in: -0.2...0.2)
            shard.fillColor = i % 3 == 0 ? .white : color
            shard.glowWidth = 6
            shard.position = point
            shard.zPosition = 51
            scene.addChild(shard)
            let dist = CGFloat.random(in: 40...120)
            let dest = CGPoint(x: point.x + cos(t) * dist, y: point.y + sin(t) * dist)
            shard.run(.sequence([
                .group([
                    .move(to: dest, duration: 0.4),
                    .scale(to: 0.1, duration: 0.4),
                    .fadeOut(withDuration: 0.4)
                ]),
                .removeFromParent()
            ]))
        }

        // Spark flashes
        for _ in 0..<10 {
            let spark = SKShapeNode(circleOfRadius: CGFloat.random(in: 1.5...4))
            spark.fillColor = SKColor(white: 1, alpha: 1)
            spark.glowWidth = 10
            spark.position = point
            scene.addChild(spark)
            let dx = CGFloat.random(in: -80...80)
            let dy = CGFloat.random(in: -80...80)
            spark.run(.sequence([
                .group([.moveBy(x: dx, y: dy, duration: 0.25), .fadeOut(withDuration: 0.25)]),
                .removeFromParent()
            ]))
        }

        // Persistent color splat (stays until match ends)
        leaveSplat(at: point, color: color, parent: splatParent, baseRadius: radius)
    }

    static func leaveSplat(at point: CGPoint, color: SKColor, parent: SKNode, baseRadius: CGFloat) {
        let splatRoot = SKNode()
        splatRoot.position = point
        splatRoot.zPosition = -2
        splatRoot.name = "splat"

        // Main blob
        let main = SKShapeNode(circleOfRadius: baseRadius * CGFloat.random(in: 0.7...1.1))
        main.fillColor = color.withAlphaComponent(0.55)
        main.strokeColor = color.withAlphaComponent(0.8)
        main.lineWidth = 1.5
        main.glowWidth = 8
        splatRoot.addChild(main)

        // Irregular droplets
        for _ in 0..<5 {
            let drop = SKShapeNode(circleOfRadius: CGFloat.random(in: 4...12))
            drop.fillColor = color.withAlphaComponent(0.4)
            drop.strokeColor = .clear
            drop.glowWidth = 4
            let a = CGFloat.random(in: 0...(2 * .pi))
            let d = CGFloat.random(in: 12...28)
            drop.position = CGPoint(x: cos(a) * d, y: sin(a) * d)
            splatRoot.addChild(drop)
        }

        // Soft outer stain
        let stain = SKShapeNode(circleOfRadius: baseRadius * 1.4)
        stain.fillColor = color.withAlphaComponent(0.15)
        stain.strokeColor = .clear
        splatRoot.addChild(stain)

        parent.addChild(splatRoot)
    }
}
