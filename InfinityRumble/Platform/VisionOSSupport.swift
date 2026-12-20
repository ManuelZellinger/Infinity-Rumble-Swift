import SwiftUI

#if os(visionOS)
import RealityKit
import ARKit

/// Official visionOS head / world tracking via ARKit.
@MainActor
final class HeadLookController: ObservableObject {
    @Published var yaw: Float = 0
    @Published var pitch: Float = 0
    @Published var looking: SIMD3<Float> = [0, 0, -1]

    private var session: ARKitSession?
    private var worldTracking: WorldTrackingProvider?
    private var task: Task<Void, Never>?

    func start() {
        guard WorldTrackingProvider.isSupported else { return }
        let wt = WorldTrackingProvider()
        let session = ARKitSession()
        self.worldTracking = wt
        self.session = session
        task = Task {
            do {
                try await session.run([wt])
                for await update in wt.cameraFrameUpdates {
                    // Device camera pose tracks head in immersive space
                    let t = update.transform
                    // Forward vector from rotation matrix (column 2, negated)
                    let forward = -SIMD3<Float>(t.columns.2.x, t.columns.2.y, t.columns.2.z)
                    await MainActor.run {
                        self.looking = simd_normalize(forward)
                        self.yaw = atan2(forward.x, -forward.z)
                        self.pitch = asin(max(-1, min(1, forward.y)))
                    }
                }
            } catch {
                // Fallback: immersion still follows the user's head via system camera
            }
        }
    }

    func stop() {
        task?.cancel()
        task = nil
        session = nil
        worldTracking = nil
    }
}

struct VisionImmersiveArena: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var head = HeadLookController()

    var body: some View {
        RealityView { content in
            let anchor = AnchorEntity(world: .zero)

            let floorMesh = MeshResource.generatePlane(width: 4.5, depth: 3.2, cornerRadius: 0.35)
            var floorMat = SimpleMaterial(color: .init(red: 0.05, green: 0.1, blue: 0.22, alpha: 0.85), isMetallic: false)
            floorMat.roughness = 0.8
            let floor = ModelEntity(mesh: floorMesh, materials: [floorMat])
            floor.position = [0, 0, -1.6]
            anchor.addChild(floor)

            let rim = ModelEntity(
                mesh: .generateBox(size: [4.6, 0.04, 3.3], cornerRadius: 0.3),
                materials: [UnlitMaterial(color: .cyan)]
            )
            rim.position = [0, 0.02, -1.6]
            rim.scale = [1, 0.15, 1]
            anchor.addChild(rim)

            let ball = VisionBallFactory.make(radius: 0.12, color: .init(red: 0.75, green: 0.15, blue: 0.95, alpha: 1))
            ball.position = [0, 0.14, -1.2]
            ball.name = "playerBall"
            anchor.addChild(ball)

            // Aim reticle in head look direction (updated in update:)
            let reticle = ModelEntity(
                mesh: .generateSphere(radius: 0.02),
                materials: [UnlitMaterial(color: .cyan)]
            )
            reticle.name = "lookReticle"
            reticle.position = [0, 1.4, -2.0]
            anchor.addChild(reticle)

            for i in 0..<3 {
                let a = Float(i) / 3 * .pi * 2
                let b = VisionBallFactory.make(
                    radius: 0.1,
                    color: .init(hue: CGFloat(i) / 3, saturation: 0.85, brightness: 0.95, alpha: 1)
                )
                b.position = [sin(a) * 0.7, 0.12, -1.6 + cos(a) * 0.45]
                anchor.addChild(b)
            }

            content.add(anchor)
        } update: { content in
            // Place reticle along head forward from approximate eye height
            guard let root = content.entities.first else { return }
            if let reticle = root.findEntity(named: "lookReticle") {
                let origin = SIMD3<Float>(0, 1.35, 0)
                reticle.position = origin + head.looking * 2.2
            }
            if let ball = root.findEntity(named: "playerBall") {
                // Orient ball yaw toward head look (horizontal)
                let y = head.yaw
                ball.orientation = simd_quatf(angle: y, axis: [0, 1, 0])
            }
        }
        .onAppear { head.start() }
        .onDisappear { head.stop() }
    }
}

enum VisionBallFactory {
    static func make(radius: Float, color: UIColor) -> ModelEntity {
        let mesh = MeshResource.generateSphere(radius: radius)
        var mat = SimpleMaterial()
        mat.color = .init(tint: color, texture: nil)
        mat.metallic = 0.35
        mat.roughness = 0.22
        let e = ModelEntity(mesh: mesh, materials: [mat])
        let shell = ModelEntity(
            mesh: .generateSphere(radius: radius * 1.08),
            materials: [UnlitMaterial(color: color.withAlphaComponent(0.25))]
        )
        e.addChild(shell)
        return e
    }
}

struct VisionPlayContainer: View {
    @EnvironmentObject private var appState: AppState
    @State private var showImmersive = false

    var body: some View {
        VStack(spacing: 16) {
            Text("Infinity Rumble").font(.largeTitle.weight(.black))
            Text(appState.language == "de"
                  ? "Kopf drehen = umsehen & zielen (ARKit World Tracking)"
                  : "Turn your head = look & aim (ARKit World Tracking)")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button { showImmersive = true } label: {
                Label(appState.language == "de" ? "Arena betreten" : "Enter arena", systemImage: "visionpro")
                    .font(.headline)
            }
            .buttonStyle(.borderedProminent)
        }
        .glassBackgroundEffect()
        .padding(24)
        .fullScreenCover(isPresented: $showImmersive) {
            VisionImmersiveArena()
        }
    }
}
#else

struct VisionPlayContainer: View {
    var body: some View { Text("visionOS only") }
}

#endif
