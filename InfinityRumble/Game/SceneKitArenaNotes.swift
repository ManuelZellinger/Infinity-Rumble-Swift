import Foundation

#if canImport(SceneKit)
import SceneKit

/// Hook for full SceneKit/RealityKit upgrade (Vision Pro / true 3D).
/// Current gameplay uses SpriteKit with simulated roll + lighting.
enum SceneKitArenaBridge {
    static func makePrototypeBall(radius: CGFloat, color: Any) -> SCNNode {
        let sphere = SCNSphere(radius: radius)
        sphere.segmentCount = 48
        if let m = sphere.firstMaterial {
            m.lightingModel = .physicallyBased
            m.roughness.contents = 0.25
            m.metalness.contents = 0.35
            m.diffuse.contents = color
        }
        let node = SCNNode(geometry: sphere)
        // Face plane would be a billboard child constrained to camera
        return node
    }
}
#endif
