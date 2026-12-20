import SwiftUI

#if os(visionOS)
import RealityKit
import ARKit

/// Immersive arena — feel inside the match (Vision Pro).
struct VisionImmersiveArena: View {
    @EnvironmentObject private var appState: AppState
    @State private var immersion: ImmersionStyle = .mixed

    var body: some View {
        RealityView { content in
            let anchor = AnchorEntity(world: .zero)

            // Floor plate
            let floorMesh = MeshResource.generatePlane(width: 4.5, depth: 3.2, cornerRadius: 0.35)
            var floorMat = SimpleMaterial(color: .init(red: 0.05, green: 0.1, blue: 0.22, alpha: 0.85), isMetallic: false)
            floorMat.roughness = 0.8
            let floor = ModelEntity(mesh: floorMesh, materials: [floorMat])
            floor.position = [0, 0, -1.6]
            anchor.addChild(floor)

            // Neon rim
            let rim = ModelEntity(
                mesh: .generateBox(size: [4.6, 0.04, 3.3], cornerRadius: 0.3),
                materials: [UnlitMaterial(color: .cyan)]
            )
            rim.position = [0, 0.02, -1.6]
            rim.scale = [1, 0.15, 1]
            anchor.addChild(rim)

            // Player ball — PBR glass-ish
            let ball = VisionBallFactory.make(radius: 0.12, color: .init(red: 0.75, green: 0.15, blue: 0.95, alpha: 1))
            ball.position = [0, 0.14, -1.2]
            ball.name = "playerBall"
            anchor.addChild(ball)

            // Bots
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
            // Future: sync transforms from match state / GameKit
        }
        .gesture(
            DragGesture().onChanged { _ in
                // Pointing / drag aim placeholder
            }
        )
        .preferredSurroundingsEffect(.systemDark)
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

        // Soft glow proxy (slightly larger unlit shell)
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
            Text("Infinity Rumble")
                .font(.largeTitle.weight(.black))
            Text(appState.language == "de"
                  ? "Immersiv: du stehst in der Arena."
                  : "Immersive: you stand in the arena.")
                .foregroundStyle(.secondary)
            Button {
                showImmersive = true
            } label: {
                Label(appState.language == "de" ? "Arena betreten" : "Enter arena",
                      systemImage: "visionpro")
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
    var body: some View {
        Text("visionOS only")
    }
}

#endif
