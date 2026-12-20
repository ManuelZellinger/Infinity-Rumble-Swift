import SwiftUI
import RealityKit
import Combine

#if os(visionOS) || os(iOS)

/// Echte 3D-Arena auf RealityKit (Kugeln = Entities + Physics).
@MainActor
final class RealityArenaGame: ObservableObject {
    @Published var scoreLocal = 0
    @Published var ended = false

    private(set) var root = Entity()
    private var player: ModelEntity?
    private var bots: [ModelEntity] = []
    private var facing = SIMD3<Float>(0, 0, -1)
    private var moveInput = SIMD2<Float>.zero
    private var lastFire: TimeInterval = 0

    func buildWorld() {
        root = Entity()
        root.name = "arenaRoot"

        // Floor
        let floorMesh = MeshResource.generatePlane(width: 6, depth: 4, cornerRadius: 0.4)
        var floorMat = SimpleMaterial(color: .init(red: 0.04, green: 0.08, blue: 0.18, alpha: 0.95), isMetallic: false)
        floorMat.roughness = 0.85
        let floor = ModelEntity(mesh: floorMesh, materials: [floorMat])
        floor.position = [0, 0, 0]
        floor.name = "floor"
        // Static collision
        floor.components.set(CollisionComponent(shapes: [.generateBox(size: [6, 0.05, 4])]))
        floor.components.set(PhysicsBodyComponent(massProperties: .default, material: .default, mode: .static))
        root.addChild(floor)

        // Neon rim (unlit)
        let rim = ModelEntity(
            mesh: .generateBox(size: [6.1, 0.06, 4.1], cornerRadius: 0.35),
            materials: [UnlitMaterial(color: .cyan)]
        )
        rim.position = [0, 0.03, 0]
        rim.scale = [1, 0.2, 1]
        root.addChild(rim)

        // Lights
        let light = Entity()
        light.components.set(PointLightComponent(color: .white, intensity: 8000, attenuationRadius: 8))
        light.position = [0, 2.5, 0]
        root.addChild(light)

        let fill = Entity()
        fill.components.set(PointLightComponent(color: .cyan, intensity: 2500, attenuationRadius: 6))
        fill.position = [1.5, 1.2, 1]
        root.addChild(fill)

        // Player ball
        let p = makeBall(radius: 0.18, color: .init(red: 0.75, green: 0.15, blue: 0.95, alpha: 1), name: "player")
        p.position = [0, 0.18, 0.8]
        root.addChild(p)
        player = p

        // Bots
        bots.removeAll()
        for i in 0..<3 {
            let a = Float(i) / 3 * Float.pi * 2
            let hue = CGFloat(i) / 3
            let b = makeBall(
                radius: 0.16,
                color: .init(hue: hue, saturation: 0.85, brightness: 0.95, alpha: 1),
                name: "bot_\(i)"
            )
            b.position = [sin(a) * 1.2, 0.16, cos(a) * 0.9 - 0.2]
            root.addChild(b)
            bots.append(b)
        }

        ended = false
        scoreLocal = 0
    }

    private func makeBall(radius: Float, color: UIColor, name: String) -> ModelEntity {
        let mesh = MeshResource.generateSphere(radius: radius)
        var mat = SimpleMaterial()
        mat.color = .init(tint: color, texture: nil)
        mat.metallic = 0.42
        mat.roughness = 0.18
        let e = ModelEntity(mesh: mesh, materials: [mat])
        e.name = name

        // Liquid shell
        let shell = ModelEntity(
            mesh: .generateSphere(radius: radius * 1.06),
            materials: [UnlitMaterial(color: color.withAlphaComponent(0.22))]
        )
        e.addChild(shell)

        // Physics: dynamic sphere
        let shape = ShapeResource.generateSphere(radius: radius)
        e.components.set(CollisionComponent(shapes: [shape]))
        var body = PhysicsBodyComponent(
            massProperties: .init(shape: shape),
            material: PhysicsMaterialResource.generate(friction: 0.35, restitution: 0.35),
            mode: .dynamic
        )
        body.isAffectedByGravity = true
        e.components.set(body)
        e.components.set(PhysicsMotionComponent())

        return e
    }

    func setMove(x: Float, y: Float) {
        moveInput = SIMD2(x, y)
    }

    func setFacing(_ forward: SIMD3<Float>) {
        let f = simd_normalize(SIMD3<Float>(forward.x, 0, forward.z))
        if simd_length(f) > 0.01 { facing = f }
    }

    /// Call ~60 Hz from display link / update
    func tick(dt: Float) {
        guard !ended, let player else { return }

        // Force along facing / strafe
        let forward = facing
        let right = simd_normalize(SIMD3<Float>(-forward.z, 0, forward.x))
        let wish = forward * moveInput.y + right * moveInput.x
        let speed: Float = 3.2
        if var motion = player.components[PhysicsMotionComponent.self] {
            var v = motion.linearVelocity
            v.x += wish.x * speed * dt * 8
            v.z += wish.z * speed * dt * 8
            // damping
            v.x *= 0.92
            v.z *= 0.92
            motion.linearVelocity = v
            player.components.set(motion)
        }

        // Keep on floor-ish
        var pos = player.position
        if pos.y < 0.18 { pos.y = 0.18; player.position = pos }

        // Simple bot drift
        for b in bots {
            if var m = b.components[PhysicsMotionComponent.self] {
                let toP = player.position - b.position
                let dir = simd_normalize(SIMD3<Float>(toP.x, 0, toP.z))
                m.linearVelocity.x += dir.x * 1.5 * dt
                m.linearVelocity.z += dir.z * 1.5 * dt
                b.components.set(m)
            }
        }
    }

    func fire() {
        guard !ended, let player else { return }
        let now = Date().timeIntervalSinceReferenceDate
        guard now - lastFire > 0.2 else { return }
        lastFire = now

        let bullet = ModelEntity(
            mesh: .generateSphere(radius: 0.04),
            materials: [UnlitMaterial(color: .red)]
        )
        bullet.position = player.position + facing * 0.3 + SIMD3<Float>(0, 0.1, 0)
        bullet.components.set(CollisionComponent(shapes: [.generateSphere(radius: 0.04)]))
        var body = PhysicsBodyComponent(
            massProperties: .init(shape: .generateSphere(radius: 0.04)),
            material: .default,
            mode: .dynamic
        )
        body.isAffectedByGravity = false
        bullet.components.set(body)
        var motion = PhysicsMotionComponent()
        motion.linearVelocity = facing * 8
        bullet.components.set(motion)
        root.addChild(bullet)

        // Remove after short time
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 800_000_000)
            bullet.removeFromParent()
        }

        scoreLocal += 1
    }

    func shove() {
        guard let player else { return }
        if var motion = player.components[PhysicsMotionComponent.self] {
            motion.linearVelocity += facing * 4
            player.components.set(motion)
        }
        for b in bots {
            let d = simd_length(b.position - player.position)
            if d < 0.55, var m = b.components[PhysicsMotionComponent.self] {
                m.linearVelocity += facing * 5
                b.components.set(m)
                scoreLocal += 1
            }
        }
    }
}

// MARK: - SwiftUI host (iOS / visionOS)

struct RealityArenaView: View {
    @StateObject private var game = RealityArenaGame()
    @State private var drag: CGSize = .zero

    var body: some View {
        RealityView { content in
            game.buildWorld()
            content.add(game.root)
        } update: { content in
            // Continuous tick approximate
            game.tick(dt: 1 / 60)
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { v in
                    let x = Float(v.translation.width / 80)
                    let y = Float(-v.translation.height / 80)
                    game.setMove(x: max(-1, min(1, x)), y: max(-1, min(1, y)))
                }
                .onEnded { _ in game.setMove(x: 0, y: 0) }
        )
        .simultaneousGesture(
            SpatialTapGesture().onEnded { _ in game.fire() }
        )
        .overlay(alignment: .bottom) {
            HStack {
                Text("KO-ish \(game.scoreLocal)")
                    .padding(8)
                    .background(.ultraThinMaterial, in: Capsule())
                Spacer()
                Button("Shove") { game.shove() }
                    .buttonStyle(.borderedProminent)
            }
            .padding()
        }
    }
}

#else

struct RealityArenaView: View {
    var body: some View {
        Text("RealityKit 3D requires iOS / visionOS")
            .padding()
    }
}

#endif
