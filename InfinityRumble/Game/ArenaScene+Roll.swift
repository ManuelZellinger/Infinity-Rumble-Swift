import SpriteKit

extension ArenaScene {
    /// Call each frame with velocity to spin shell while face stays upright.
    func applyPlayerRoll(velocity: CGVector) {
        guard let player,
              let ball = player.children.first(where: { $0.name == "neonBall" }) else { return }
        NeonBallFactory.applyRoll(ball, dx: velocity.dx * (1.0 / 60.0), dy: velocity.dy * (1.0 / 60.0), radius: 26)
        // Keep face upright relative to camera/world
        if let face = ball.childNode(withName: "faceBillboard") {
            face.zRotation = -ball.zRotation
        }
    }

    func playerEmoteEliminate() {
        guard let player,
              let ball = player.children.first(where: { $0.name == "neonBall" }) else { return }
        NeonBallFactory.playEventEmote(ball, event: "eliminate", equippedStyle: "tongue")
    }
}
