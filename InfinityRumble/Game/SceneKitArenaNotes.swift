import Foundation

#if canImport(SceneKit)
import SceneKit

/// Stronger 3D path for iOS/macOS (SceneKit) — PBR balls, lighting, camera.
enum SceneKitArenaFactory {
    static func makeScene() -> SCNScene {
        let scene = SCNScene()
        scene.background.contents = UIColor(red: 0.02, green: 0.03, blue: 0.08, alpha: 1)

        let ambient = SCNNode()
        ambient.light = SCNLight()
        ambient.light?.type = .ambient
        ambient.light?.intensity = 300
        ambient.light?.color = UIColor.cyan.withAlphaComponent(0.4)
        scene.rootNode.addChildNode(ambient)

        let key = SCNNode()
        key.light = SCNLight()
        key.light?.type = .directional
        key.light?.intensity = 800
        key.eulerAngles = SCNVector3(-0.9, 0.4, 0)
        scene.rootNode.addChildNode(key)

        // Arena floor
        let floor = SCNNode(geometry: SCNFloor())
        floor.geometry?.firstMaterial?.diffuse.contents = UIColor(red: 0.06, green: 0.1, blue: 0.2, alpha: 1)
        floor.geometry?.firstMaterial?.roughness.contents = 0.85
        scene.rootNode.addChildNode(floor)

        // Neon ball
        let ball = makeBall(radius: 0.28, color: UIColor(red: 0.75, green: 0.15, blue: 0.95, alpha: 1))
        ball.position = SCNVector3(0, 0.28, 0)
        ball.name = "player"
        scene.rootNode.addChildNode(ball)

        let cam = SCNNode()
        cam.camera = SCNCamera()
        cam.camera?.fieldOfView = 55
        cam.camera?.wantsHDR = true
        cam.position = SCNVector3(0, 1.2, 2.4)
        cam.look(at: SCNVector3(0, 0.2, 0))
        scene.rootNode.addChildNode(cam)

        return scene
    }

    static func makeBall(radius: CGFloat, color: UIColor) -> SCNNode {
        let sphere = SCNSphere(radius: radius)
        sphere.segmentCount = 64
        if let m = sphere.firstMaterial {
            m.lightingModel = .physicallyBased
            m.diffuse.contents = color
            m.metalness.contents = 0.4
            m.roughness.contents = 0.2
            m.emission.contents = color.withAlphaComponent(0.15)
        }
        let node = SCNNode(geometry: sphere)

        // Face billboard plane (always camera-facing via constraint when added to scene)
        let plane = SCNPlane(width: radius * 1.1, height: radius * 0.55)
        plane.firstMaterial?.diffuse.contents = UIColor(white: 0.05, alpha: 0.92)
        plane.firstMaterial?.isDoubleSided = true
        let face = SCNNode(geometry: plane)
        face.position = SCNVector3(0, 0.02, radius * 0.85)
        face.name = "face"
        node.addChildNode(face)

        return node
    }

    static func applyRoll(node: SCNNode, dx: Float, dz: Float, radius: Float) {
        let dist = sqrt(dx * dx + dz * dz)
        guard dist > 0.0001 else { return }
        let angle = dist / radius
        node.eulerAngles.x -= angle * (dz >= 0 ? 1 : -1)
        node.eulerAngles.z += angle * (dx >= 0 ? 1 : -1)
        // Keep face readable
        if let face = node.childNode(withName: "face", recursively: false) {
            face.eulerAngles = SCNVector3(-node.eulerAngles.x, 0, -node.eulerAngles.z)
        }
    }
}
#endif
