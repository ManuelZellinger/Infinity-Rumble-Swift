import SpriteKit

/// Flüssige / physikalisch wirkende Effekte für Arena & UI-nah.
enum FluidGlassFX {

    /// Expanding liquid ripple on arena surface
    static func ripple(at point: CGPoint, color: SKColor, in scene: SKScene) {
        for i in 0..<3 {
            let ring = SKShapeNode(circleOfRadius: 8)
            ring.strokeColor = color.withAlphaComponent(0.7 - CGFloat(i) * 0.15)
            ring.lineWidth = 2.5 - CGFloat(i) * 0.4
            ring.fillColor = .clear
            ring.glowWidth = 10
            ring.position = point
            ring.zPosition = 40
            scene.addChild(ring)
            let delay = 0.08 * Double(i)
            ring.run(.sequence([
                .wait(forDuration: delay),
                .group([
                    .scale(to: 5 + CGFloat(i), duration: 0.55),
                    .fadeOut(withDuration: 0.55)
                ]),
                .removeFromParent()
            ]))
        }
    }

    /// Soft blob that settles like liquid then fades slightly
    static func liquidBlob(at point: CGPoint, color: SKColor, parent: SKNode) {
        let blob = SKShapeNode(circleOfRadius: CGFloat.random(in: 10...18))
        blob.fillColor = color.withAlphaComponent(0.35)
        blob.strokeColor = color.withAlphaComponent(0.5)
        blob.glowWidth = 6
        blob.position = point
        blob.setScale(0.3)
        parent.addChild(blob)
        blob.run(.sequence([
            .scale(to: 1.0, duration: 0.35),
            .scale(to: 0.92, duration: 0.2)
        ]))
    }

    /// Screen-space punch shake on a node
    static func impactShake(_ node: SKNode, amount: CGFloat = 6) {
        node.run(.sequence([
            .moveBy(x: amount, y: 0, duration: 0.03),
            .moveBy(x: -amount * 2, y: 0, duration: 0.04),
            .moveBy(x: amount, y: 0, duration: 0.03)
        ]))
    }
}
